let
  wallpaperPath = ../../../../wallpaper/yuuki_makoto__persona_3__e5336344.png;
  # Noctalia Community – SeaBed (dark)
  seaBed = {
    primary = "#87E1DC";
    surface = "#0E2231";
    surfaceContainer = "#2D273E";
    onSurface = "#E9F0F2";
    onSurfaceVariant = "#A9A7BC";
    error = "#CFA372";
  };
in
{
  Background = "${wallpaperPath}";
  DimBackground = 0.43;
  FormPosition = "left";
  HaveFormBackground = false;
  PartialBlur = false;
  FullBlur = false;
  RoundCorners = 2;
  HideVirtualKeyboard = true;

  Font = "Geist Pixel";
  FontSize = 18;
  Locale = "en_GB";
  HourFormat = "HH:mm";
  DateFormat = "dddd d MMMM";

  BackgroundColor = seaBed.surface;
  DimBackgroundColor = seaBed.surface;
  FormBackgroundColor = seaBed.surface;
  HeaderTextColor = seaBed.onSurface;
  TimeTextColor = seaBed.onSurface;
  DateTextColor = seaBed.primary;

  LoginFieldBackgroundColor = seaBed.surfaceContainer;
  PasswordFieldBackgroundColor = seaBed.surfaceContainer;
  LoginFieldTextColor = seaBed.onSurface;
  PasswordFieldTextColor = seaBed.onSurface;
  PlaceholderTextColor = seaBed.onSurfaceVariant;
  UserIconColor = seaBed.primary;
  PasswordIconColor = seaBed.primary;
  LoginButtonBackgroundColor = seaBed.primary;
  LoginButtonTextColor = seaBed.onSurface;
  WarningColor = seaBed.error;

  SystemButtonsIconsColor = seaBed.onSurface;
  SessionButtonTextColor = seaBed.onSurfaceVariant;
  VirtualKeyboardButtonTextColor = seaBed.onSurfaceVariant;
  DropdownBackgroundColor = seaBed.surface;
  DropdownSelectedBackgroundColor = seaBed.surfaceContainer;
  DropdownTextColor = seaBed.onSurface;
  HighlightTextColor = seaBed.onSurface;
  HighlightBackgroundColor = seaBed.surfaceContainer;
  HighlightBorderColor = seaBed.primary;
  HoverUserIconColor = seaBed.onSurface;
  HoverPasswordIconColor = seaBed.onSurface;
  HoverSystemButtonsIconsColor = seaBed.primary;
  HoverSessionButtonTextColor = seaBed.primary;
  HoverVirtualKeyboardButtonTextColor = seaBed.primary;

  TranslatePlaceholderUsername = "Username";
  TranslatePlaceholderPassword = "Password";
  TranslateLogin = "Login";
  TranslateLoginFailedWarning = "Login failed";
  TranslateCapslockWarning = "Caps Lock is on";
  TranslateSuspend = "Suspend";
  TranslateHibernate = "Hibernate";
  TranslateReboot = "Restart";
  TranslateShutdown = "Shut down";
  TranslateSessionSelection = "Session";
  TranslateVirtualKeyboardButtonOn = "Virtual Keyboard (on)";
  TranslateVirtualKeyboardButtonOff = "Virtual Keyboard (off)";
}
