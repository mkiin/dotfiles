{ den, ... }:
{
  den.aspects.development.shell.btop = {
    noctalia-templates.builtin = [ "btop" ];

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.btop ];
      };

    homeManager =
      { host, ... }:
      {
        programs.btop = {
          enable = true;
          settings = {
            color_theme = if host.hasAspect den.aspects.desktop.shell.noctalia then "noctalia" else "Default";
            theme_background = false;
            truecolor = true;
            rounded_corners = true;
            terminal_sync = true;
            graph_symbol = "braille";

            shown_boxes = "cpu mem net proc";
            update_ms = 1000;

            cpu_single_graph = true;
            show_gpu_info = "Auto";
            show_coretemp = true;
            show_cpu_watts = true;
            clock_format = "%X";

            mem_graphs = false;
            show_disks = true;
            show_swap = true;

            net_auto = true;
            net_sync = true;

            proc_sorting = "memory";
            proc_mem_bytes = true;
            proc_cpu_graphs = true;
          };
        };
      };
  };
}
