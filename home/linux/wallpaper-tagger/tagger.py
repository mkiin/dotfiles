import argparse
import ctypes
import hashlib
import json
import os
import re
import sys
from pathlib import Path


def load_pixai_model():
    import torch
    from huggingface_hub import snapshot_download
    from transformers import AutoImageProcessor, AutoModel

    if not torch.cuda.is_available():
        raise SystemExit("wallpaper-tagger requires a CUDA GPU.")

    model_dir = snapshot_download(
        "pixai-labs/pixai-tagger-v1.0",
        allow_patterns=[
            "config.json",
            "preprocessor_config.json",
            "tagger_pipeline.py",
            "model.safetensors",
        ],
    )
    processor = AutoImageProcessor.from_pretrained(model_dir, trust_remote_code=True)
    model = (
        AutoModel.from_pretrained(model_dir, trust_remote_code=True).to("cuda").eval()
    )
    return model, processor


def highest_scoring_tags(logits, config) -> dict[str, str]:
    tags = {}
    offset = 0
    for category, count in config.tags_split:
        if category in ("character", "copyright"):
            category_scores = logits[offset : offset + count]
            index = offset + category_scores.argmax().item()
            tags[category] = config.tags[index]
        offset += count
    return tags


def infer_image_tags(path, model, processor) -> dict[str, str]:
    import torch
    from PIL import Image

    with Image.open(path) as image:
        pixels = processor(images=image, return_tensors="pt")["pixel_values"]
    with torch.inference_mode():
        logits = model(pixels.to(device=model.device, dtype=model.dtype))[0]
    return highest_scoring_tags(logits, model.config)


def strip_tag_qualifiers(tag: str) -> str:
    # Remove the innermost parentheses first for nested qualifiers.
    while (cleaned := re.sub(r"_?\([^()]*\)", "", tag)) != tag:
        tag = cleaned
    return tag


def tagged_filename(path: Path, tags: dict[str, str]) -> str:
    with path.open("rb") as image:
        digest = hashlib.file_digest(image, "sha256").hexdigest()[:8]
    character = strip_tag_qualifiers(tags["character"])
    copyright = strip_tag_qualifiers(tags["copyright"])
    stem = f"{character}__{copyright}"
    safe_stem = re.sub(r'[<>:"/\\|?*\x00-\x1f\x7f]', "_", stem)
    return f"{safe_stem}__{digest}{path.suffix}"


def rename_image(path: Path, tags: dict[str, str]) -> Path:
    target = path.with_name(tagged_filename(path, tags))
    if target == path:
        return path

    # Linux renameat2 with RENAME_NOREPLACE checks for collisions atomically.
    at_fdcwd = -100
    rename_noreplace = 1
    libc = ctypes.CDLL(None, use_errno=True)
    if libc.renameat2(
        at_fdcwd, os.fsencode(path), at_fdcwd, os.fsencode(target), rename_noreplace
    ):
        error = ctypes.get_errno()
        raise OSError(error, os.strerror(error), str(path), None, str(target))
    return target


def read_tagged_names(history_file: Path) -> set[str]:
    try:
        return set(history_file.read_text(encoding="utf-8").splitlines())
    except FileNotFoundError:
        return set()


def record_tagged_name(history_file: Path, filename: str):
    with history_file.open("a", encoding="utf-8") as history:
        history.write(filename + "\n")


def is_wallpaper_image(path: Path) -> bool:
    return (
        path.suffix.lower() in {".jpg", ".jpeg", ".png", ".webp"}
        and not path.is_symlink()
        and path.is_file()
    )


def tag_images(images: list[Path], history_file: Path) -> int:
    tagged_names = read_tagged_names(history_file)
    untagged = [image for image in images if image.name not in tagged_names]
    if not untagged:
        return 0

    model, processor = load_pixai_model()
    exit_code = 0
    for path in untagged:
        try:
            tags = infer_image_tags(path, model, processor)
            output_path = rename_image(path, tags)
            record_tagged_name(history_file, output_path.name)
        except OSError as error:
            print(f"wallpaper-tagger: {path}: {error}", file=sys.stderr)
            exit_code = 1
            continue
        print(json.dumps({"path": str(output_path), **tags}, ensure_ascii=False))
    return exit_code


def tag_directory(directory: Path) -> int:
    images = sorted(path for path in directory.iterdir() if is_wallpaper_image(path))
    return tag_images(images, directory / "tagged-history")


def parse_args():
    parser = argparse.ArgumentParser(
        prog="wallpaper-tagger",
        description="Tag and rename unrecorded images in the current directory.",
    )
    target = parser.add_mutually_exclusive_group()
    target.add_argument(
        "--tagged",
        type=Path,
        metavar="IMAGE",
        help="Tag and rename just this image, using tagged-history in its directory.",
    )
    target.add_argument(
        "--dir",
        type=Path,
        nargs="?",
        default=Path("."),
        const=Path(os.environ.get("WALLPAPER_TAGGER_DIR", "wallpaper")),
        metavar="DIR",
        help="Tag images directly in DIR. Omit DIR to use the configured wallpaper directory.",
    )
    args = parser.parse_args()
    if args.tagged is not None and not is_wallpaper_image(args.tagged):
        parser.error(f"expected a regular JPEG, PNG or WebP file: {args.tagged}")
    return args


def main() -> int:
    args = parse_args()
    if args.tagged is not None:
        return tag_images([args.tagged], args.tagged.parent / "tagged-history")
    return tag_directory(args.dir)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except OSError as error:
        sys.exit(f"wallpaper-tagger: {error}")
