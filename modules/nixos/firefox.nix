{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.firefox = {
    enable = true;

    # English UI, Dutch Intl formatting. autoConfig (not preferences) because
    # use_os_locales is not on the policies.json allowlist.
    autoConfig = ''
      defaultPref("intl.locale.requested", "en-US");
      defaultPref("intl.regional_prefs.use_os_locales", true);
    '';
  };

  # Firefox reads only LC_ALL/LC_MESSAGES/LANG, not per-category LC_*.
  # hiPrio shadows the firefox package added by the module.
  environment.systemPackages = [
    (lib.hiPrio (
      pkgs.writeShellScriptBin "firefox" ''
        unset LC_ALL LC_MESSAGES
        export LANG=nl_NL.UTF-8
        exec ${config.programs.firefox.finalPackage}/bin/firefox "$@"
      ''
    ))
  ];
}
