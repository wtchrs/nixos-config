# Based on original gist by aiden1999
# Source: https://gist.github.com/aiden1999/509a54e7665c6da1b115c24686eac14c

{ flake, lib, ... }:

let
  colors = flake.self.lib.colors;
in
{
  programs.starship = {
    enable = true;

    settings = {
      "$schema" = "https://starship.rs/config-schema.json";

      format = lib.concatStrings [
        "[](accentStrong)"
        "$os$username[@](bg:accentStrong fg:background)$hostname$sudo$nix_shell$shlvl"
        "[](bg:accent fg:accentStrong)"
        "$directory"
        "[](bg:accentBright fg:accent)"
        "$git_branch$git_metrics$git_status"
        "[](bg:accentAlt fg:accentBright)"
        "($package$bun$c$cmake$deno$dotnet$elixir$erlang$gleam$golang$haskell"
        "$helm$java$julia$kotlin$gradle$lua$nodejs$php$python$ruby$rust"
        "$scala$swift$terraform$typst$vagrant$zig[ ](fg:background bg:accentAlt))"
        "[](bg:foreground fg:accentAlt)"
        "$cmd_duration"
        "[](bg:none fg:foreground)"

        "$line_break"

        "$character"
      ];

      continuation_prompt = "[  ](muted)";
      palette = "theme";
      # Starship lowercases style tokens before it looks up palette names.
      palettes.theme = lib.mapAttrs' (name: value: lib.nameValuePair (lib.toLower name) value) colors.ui;

      git_branch = {
        format = "[ $symbol$branch(:$remote_branch) ]($style)";
        symbol = "󰘬 ";
        style = "fg:background bg:accentBright";
      };

      git_metrics = {
        format = "[+$added/-$deleted ](fg:background bg:accentBright)";
        disabled = true;
      };

      git_status = {
        format = "[$all_status$ahead_behind]($style)";
        style = "fg:background bg:accentBright";

        modified = " \${count} ";
        staged = " \${count} ";
        renamed = " \${count} ";
        deleted = " \${count} ";
        ahead = " \${count} ";
        behind = " \${count} ";
        diverged = "  \${ahead_count} \${behind_count} ";
        up_to_date = " ";
        untracked = " \${count} ";
        stashed = " \${count} ";
        typechanged = "  ";
        conflicted = " \${count} ";
      };

      nix_shell = {
        disabled = false;
        impure_msg = "";
        symbol = " ";
        style = "fg:background bg:accentStrong";
        format = "[$symbol$state]($style)";
      };

      shlvl = {
        disabled = false;
        symbol = "";
        style = "fg:background bg:accentStrong";
        format = "[$symbol$shlvl]($style)";
      };

      bun = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      c = {
        symbol = " ";
        format = "[ $symbol($version(-$name))]($style)";
        style = "fg:background bg:accentAlt";
      };

      cpp = {
        symbol = " ";
        format = "[ $symbol($version(-$name))]($style)";
        style = "fg:background bg:accentAlt";
      };

      cmake = {
        symbol = "󰔷 ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      deno = {
        symbol = "🦕 ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      dotnet = {
        symbol = " ";
        format = "[ $symbol($version)( $tfm)]($style)";
        style = "fg:background bg:accentAlt";
      };

      elixir = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      erlang = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      gleam = {
        symbol = "⭐ ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      golang = {
        symbol = " ";
        format = "[ $symbol($version)( mod $mod_version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      haskell = {
        symbol = " ";
        format = "[ $symbol($ghc_version)( $snapshot)]($style)";
        style = "fg:background bg:accentAlt";
      };

      helm = {
        symbol = "⎈ ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      java = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      julia = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      kotlin = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      gradle = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      lua = {
        symbol = "󰢱 ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      python = {
        symbol = "󰌠 ";
        format = "[ $symbol$pyenv_prefix($version)(\\($virtualenv\\))]($style)";
        style = "fg:background bg:accentAlt";
      };

      nodejs = {
        symbol = " ";
        format = "[ $symbol($version)( req $engines_version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      php = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      ruby = {
        symbol = " ";
        format = "[ $symbol($version)(@$gemset)]($style)";
        style = "fg:background bg:accentAlt";
      };

      rust = {
        symbol = " ";
        format = "[ $symbol($numver)(-$toolchain)]($style)";
        style = "fg:background bg:accentAlt";
      };

      scala = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      swift = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      terraform = {
        symbol = " ";
        format = "[ $symbol$workspace( $version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      typst = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      vagrant = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      zig = {
        symbol = " ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      package = {
        symbol = "󰏗 ";
        format = "[ $symbol($version)]($style)";
        style = "fg:background bg:accentAlt";
      };

      hostname = {
        ssh_only = false;
        style = "fg:background bg:accentStrong";
        format = "[$ssh_symbol$hostname ]($style)";
        ssh_symbol = " ";
      };

      os = {
        style = "fg:background bg:accentStrong";
        disabled = false;

        symbols = {
          Alpaquita = " ";
          Alpine = " ";
          AlmaLinux = " ";
          Amazon = " ";
          Android = " ";
          AOSC = " ";
          Arch = " ";
          Artix = " ";
          CachyOS = " ";
          CentOS = " ";
          Debian = " ";
          DragonFly = " ";
          Emscripten = " ";
          EndeavourOS = " ";
          Fedora = " ";
          FreeBSD = " ";
          Garuda = "󰛓 ";
          Gentoo = " ";
          HardenedBSD = "󰞌 ";
          Illumos = "󰈸 ";
          Kali = " ";
          Linux = " ";
          Mabox = " ";
          Macos = " ";
          Manjaro = " ";
          Mariner = " ";
          MidnightBSD = " ";
          Mint = " ";
          NetBSD = " ";
          NixOS = " ";
          Nobara = " ";
          OpenBSD = "󰈺 ";
          openSUSE = " ";
          OracleLinux = "󰌷 ";
          Pop = " ";
          Raspbian = " ";
          Redhat = " ";
          RedHatEnterprise = " ";
          RockyLinux = " ";
          Redox = "󰀘 ";
          Solus = "󰠳 ";
          SUSE = " ";
          Ubuntu = " ";
          Unknown = " ";
          Void = " ";
          Windows = "󰍲 ";
        };
      };

      username = {
        show_always = true;
        format = "[$user]($style)";
        style_user = "fg:background bg:accentStrong";
      };

      directory = {
        style = "fg:background bg:accent";
        read_only = " ";
        format = "[ 󰉋 $path ]($style)[$read_only]($read_only_style)";
        read_only_style = "fg:background bold bg:accent";
      };

      sudo = {
        disabled = false;
        symbol = " ";
        style = "fg:background bg:accentStrong";
        format = "[$symbol]($style)";
      };

      cmd_duration = {
        format = "[ 󰔚 $duration ]($style)";
        style = "fg:background bg:foreground";
      };

      character = {
        success_symbol = "[ •](green)";
        error_symbol = "[ •](red)";
        vimcmd_symbol = "[  •](green)";
      };
    };
  };
}
