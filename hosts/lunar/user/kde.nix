{
  xdg.config.files = {
    "kglobalshortcutsrc".text = ''
      [ActivityManager]
      _k_friendly_name=Activity Manager

      [kwin]
      _k_friendly_name=Kwin
      Window Maximize=Ctrl+Meta+Up,none,Maximize Window
      Window Minimize=Ctrl+Meta+Down,none,Minimize Window
      Window Close=Alt+F4,none,Close Window

      [plasmashell]
      _k_friendly_name=plasmashell
      show-on-mouse-pos=none,Meta+V,Show Clipboard Items at Mouse Position

      [services][com.mitchellh.ghostty.desktop]
      _launch=Ctrl+Alt+t
      new-window=none

      [services][org.kde.spectacle.desktop]
      _launch=none
      ActiveWindowScreenShot=Alt+Print
      CurrentMonitorScreenShot=none
      FullScreenScreenShot=Meta+Print
      OpenWithoutScreenshot=none
      RecordRegion=none
      RecordScreen=Ctrl+Alt+R
      RecordWindow=none
      RectangularRegionScreenShot=Print
      WindowUnderCursorScreenShot=none
    '';
  };
}
