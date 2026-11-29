import argparse
import json


def top_tags(logits, config):
    tags = {}
    offset = 0
    for category, count in config.tags_split:
        if category in ("character", "copyright"):
            scores = logits[offset : offset + count]
            index = offset + scores.argmax().item()
            tags[category] = config.tags[index]
        offset += count
    return tags


def main():
    parser = argparse.ArgumentParser(
        prog="wallpaper-tagger", description="Print the top PixAI character and work tags."
    )
    parser.add_argument("images", metavar="IMAGE", nargs="+")
    paths = parser.parse_args().images

    import torch
    from huggingface_hub import snapshot_download
    from PIL import Image
    from transformers import AutoImageProcessor, AutoModel

    if not torch.cuda.is_available():
        parser.exit(1, "wallpaper-tagger requires a CUDA GPU.\n")

    directory = snapshot_download(
        "pixai-labs/pixai-tagger-v1.0",
        allow_patterns=["config.json", "preprocessor_config.json", "tagger_pipeline.py", "model.safetensors"],
    )
    processor = AutoImageProcessor.from_pretrained(directory, trust_remote_code=True)
    model = AutoModel.from_pretrained(directory, trust_remote_code=True).to("cuda").eval()
    with torch.inference_mode():
        for path in paths:
            with Image.open(path) as image:
                pixels = processor(images=image, return_tensors="pt")["pixel_values"]
            logits = model(pixels.to(device=model.device, dtype=model.dtype))[0]
            print(json.dumps({"path": path, **top_tags(logits, model.config)}, ensure_ascii=False))


if __name__ == "__main__":
    main()
