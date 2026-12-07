{
  den.aspects.development.shell.bottom = {
    homeManager = {
      programs.bottom = {
        enable = true;
        settings = {
          flags = {
            rate = "1s";
            default_time_value = "30s";
            hide_time = true;
            table_gap = "none";
            show_table_scroll_bar = false;
          };

          cpu = {
            default = "average";
          };

          memory_graph = {
            legend_position = "top-right";
            short_gpu_names = true;
          };

          processes = {
            columns = [
              "Name"
              "CPU%"
              "Mem%"
            ];
            default_sort = "Mem%";
            default_grouped = true;
            default_memory_value = true;
            hide_k_threads = true;
          };

          styles = {
            cpu = {
              avg_entry_color = "light magenta";
              all_entry_color = "cyan";
            };
            memory = {
              ram_color = "light magenta";
              cache_color = "cyan";
              swap_color = "yellow";
              gpu_colors = [
                "cyan"
                "yellow"
              ];
            };
            tables.headers = {
              color = "light magenta";
              bold = true;
            };
            graphs = {
              graph_color = "dark gray";
              legend_text.color = "gray";
            };
            widgets = {
              border_color = "dark gray";
              selected_border_color = "light magenta";
              widget_title.color = "light magenta";
              text.color = "white";
              selected_text = {
                color = "black";
                bg_color = "light magenta";
              };
            };
          };

          row = [
            {
              ratio = 28;
              child = [ { type = "cpu"; } ];
            }
            {
              ratio = 28;
              child = [ { type = "mem"; } ];
            }
            {
              ratio = 44;
              child = [
                {
                  type = "proc";
                  default = true;
                }
              ];
            }
          ];
        };
      };
    };
  };
}
