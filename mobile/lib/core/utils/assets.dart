/// Asset paths. Names follow the Figma layer names (snake_case).
abstract final class AppIcons {
  static const _dir = 'assets/icons';
  static const alert = '$_dir/alert.svg';
  static const apple = '$_dir/apple.svg';
  static const bin = '$_dir/bin.svg';
  static const google = '$_dir/google.svg';
  static const phone = '$_dir/phone.svg';
  static const plus = '$_dir/plus.svg';
  static const backChevron = '$_dir/back_chevron.svg';
  static const checkFilled = '$_dir/check_filled.svg';
  static const checkFilledSmall = '$_dir/check_filled_small.svg';
  static const circleEmpty = '$_dir/circle_empty.svg';
  static const circleOutline = '$_dir/circle_outline.svg';
  static const close = '$_dir/close.svg';
  static const gift = '$_dir/gift.svg';
  static const keyDelete = '$_dir/key_delete.svg';
  static const more = '$_dir/more.svg';
  static const previewLight = '$_dir/preview_light.svg';
  static const progressRing = '$_dir/progress_ring.svg';
  static const radioOff = '$_dir/radio_off.svg';
  static const radioOn = '$_dir/radio_on.svg';

  /// The "✦" before a top suggestion; no bundled font has the glyph.
  static const sparkle = '$_dir/sparkle.svg';

  // 06a More menu glyphs, outlined from Figma's text icons.
  static const menuRename = '$_dir/menu_rename.svg';
  static const menuPreview = '$_dir/menu_preview.svg';
  static const menuDuplicate = '$_dir/menu_duplicate.svg';
  static const menuShare = '$_dir/menu_share.svg';
  static const menuDelete = '$_dir/menu_delete.svg';

  /// Adjust tools (09b), hand-drawn from the reference (Figma export
  /// rate-limited).
  static const toolRotate = '$_dir/tool_rotate.svg';
  static const toolFit = '$_dir/tool_fit.svg';
  static const toolFlip = '$_dir/tool_flip.svg';
  static const toolReset = '$_dir/tool_reset.svg';
  static const checkSmall = '$_dir/check_small.svg';
  static const shareWhatsapp = '$_dir/share_whatsapp.svg';
  static const shareMore = '$_dir/share_more.svg';
  static const shareInstagram = '$_dir/share_instagram.svg';
  static const shareOpen = '$_dir/share_open.svg';
  static const helpChat = '$_dir/help_chat.svg';
  static const helpCall = '$_dir/help_call.svg';
  static const helpHome = '$_dir/help_home.svg';
  static const helpReport = '$_dir/help_report.svg';
}

abstract final class AppImages {
  static const flagNg = 'assets/images/flag_ng.png';

  /// Bindery peek on the tracker (15, 15c).
  static const binderyPeek = 'assets/images/photos/bindery_peek.jpg';

  /// Demo photo [i] (0–13): 0–9 from Figma 03, 10–13 from the 09 spreads.
  static String demoPhoto(int i) =>
      'assets/images/photos/demo_${(i + 1).toString().padLeft(2, '0')}.jpg';

  /// Shelf spine prints (02).
  static const petalPattern = 'assets/images/patterns/petal.jpg';
  static const pressedBloom = 'assets/images/patterns/pressed_bloom.jpg';

  /// Cover template faces (07), 210×262 at 1x.
  static const coverPetal = 'assets/images/covers/cover_petal.jpg';
  static const coverBoldShapes = 'assets/images/covers/cover_bold_shapes.jpg';
  static const coverPressedBloom =
      'assets/images/covers/cover_pressed_bloom.jpg';

  /// Tour pointer (T1–T3), 46×70.
  static const tourGlove = 'assets/images/tour_glove.png';
  static const _books = 'assets/images/books';
  static String cover(String book) => '$_books/cover_$book.png';
  static String spine(String book) => '$_books/spine_$book.png';
}

abstract final class AppTextures {
  /// Screen background: paper with linen weave (Surface/Paper).
  static const paper = 'assets/images/textures/paper_linen.jpg';

  /// Heavier, darker linen behind 01 Welcome only.
  static const welcomeLinen = 'assets/images/textures/welcome_linen.jpg';

  /// Linen cover cloth, laid over the cover shade.
  static const coverLinen = 'assets/images/textures/cover_linen.jpg';

  /// Cloth weave over book boards (04), tiled at 35%.
  static const bookCloth = 'assets/images/textures/book_cloth.jpg';
}
