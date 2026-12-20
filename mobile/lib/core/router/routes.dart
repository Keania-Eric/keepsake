/// Route names and paths. Screens navigate with `context.goNamed(Routes.x)`
/// or `pushNamed`. The flow is linear (design/INDEX.md › Flow and routes).
abstract final class Routes {
  static const welcome = 'welcome';
  static const welcomePath = '/';

  static const home = 'home';
  static const homePath = '/home';

  static const pick = 'pick';
  static const pickPath = '/pick';

  static const building = 'building';
  static const buildingPath = '/building';

  static const name = 'name';
  static const namePath = '/name';

  static const yourBook = 'yourBook';
  static const yourBookPath = '/your-book';

  static const cover = 'cover';
  static const coverPath = '/cover';

  /// 07b / 07c: the cover screen opened on Photo wrap in a given mode.
  static const coverFull = 'coverFull';
  static const coverFullPath = '/cover-full';
  static const coverSmall = 'coverSmall';
  static const coverSmallPath = '/cover-small';

  static const format = 'format';
  static const formatPath = '/format';

  static const edit = 'edit';
  static const editPath = '/edit';

  static const pages = 'pages';
  static const pagesPath = '/pages';

  static const preview = 'preview';
  static const previewPath = '/preview';

  static const delivery = 'delivery';
  static const deliveryPath = '/delivery';

  static const payment = 'payment';
  static const paymentPath = '/payment';

  static const placed = 'placed';
  static const placedPath = '/placed';

  static const track = 'track';
  static const trackPath = '/track';

  /// Debug-only component gallery.
  static const devGallery = 'devGallery';
  static const devGalleryPath = '/dev/gallery';

  /// Flow routes not built yet: (name, path, Figma screen).
  static const pending = <(String, String, String)>[];
}
