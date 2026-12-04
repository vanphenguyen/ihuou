import Flutter
import ImageIO
import PhotosUI
import UIKit
import UniformTypeIdentifiers
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Giữ tham chiếu mạnh: bộ chọn ảnh cần sống tới khi người dùng chọn xong.
  private let photoPicker = PhotoPickerChannel()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Cho lời nhắc hiện cả khi app đang mở. Không có dòng này iOS chỉ hiện
    // thông báo lúc app đóng hoặc ở nền. MemoMate (app đã phát hành, chạy thật)
    // cũng làm đúng như vậy, theo hướng dẫn của gói flutter_local_notifications.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Kênh chọn ảnh đại diện (BR-21). Không phải plugin: chỉ là một lệnh gọi.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "IHuouPhotoPicker") {
      photoPicker.register(with: registrar.messenger())
    }
  }
}

/// Mở bộ chọn ảnh của hệ điều hành (PHPicker) để chọn đúng một ảnh làm ảnh đại diện.
///
/// PHPicker chạy ngoài app: app KHÔNG xin quyền Thư viện ảnh và không đọc được
/// các ảnh khác, chỉ nhận ảnh người dùng chạm chọn. Vì vậy Info.plist không có
/// khóa quyền Ảnh hay Camera cho tính năng này.
///
/// Mã này nằm trong AppDelegate.swift, không tách file mới, để không phải sửa
/// project.pbxproj bằng tay (xem CLAUDE.md).
final class PhotoPickerChannel: NSObject, PHPickerViewControllerDelegate,
  UIAdaptivePresentationControllerDelegate
{
  private var pending: FlutterResult?

  /// Ảnh trả về được thu nhỏ để cạnh dài tối đa bằng số này (điểm ảnh).
  private let maxSide: CGFloat = 2048

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "ihuou/photo_picker", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "pickImage" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.pick(result: result)
    }
  }

  private func pick(result: @escaping FlutterResult) {
    // Một lần chỉ mở một bộ chọn. Lệnh thứ hai bị từ chối thay vì chồng lên nhau.
    if pending != nil {
      result(FlutterError(code: "busy", message: "Picker already open", details: nil))
      return
    }
    guard let top = topViewController() else {
      result(FlutterError(code: "no_view", message: "No view controller", details: nil))
      return
    }
    var config = PHPickerConfiguration()
    config.filter = .images
    config.selectionLimit = 1
    let picker = PHPickerViewController(configuration: config)
    picker.delegate = self
    // Vuốt xuống để đóng bộ chọn: không phải lúc nào delegate của PHPicker cũng
    // được gọi. Nếu không bắt sự kiện này thì `pending` kẹt lại và mọi lần chọn
    // sau đều báo "busy" cho tới khi mở lại app (F-32).
    picker.presentationController?.delegate = self
    pending = result
    top.present(picker, animated: true)
  }

  /// Người dùng vuốt xuống đóng bộ chọn: coi như bấm Hủy và nhả `pending`.
  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    guard let reply = pending else { return }
    pending = nil
    reply(nil)
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let reply = pending else { return }
    pending = nil

    // Không có kết quả nào: người dùng bấm Hủy. Trả null, không phải lỗi.
    guard let item = results.first?.itemProvider else {
      reply(nil)
      return
    }
    // Đã chọn một ảnh mà không đọc được thì là LỖI, không được coi như Hủy: người
    // dùng phải thấy câu báo lỗi (F-31, BR-21.5).
    guard item.hasItemConformingToTypeIdentifier(UTType.image.identifier) else {
      reply(FlutterError(code: "load_failed", message: "Not an image", details: nil))
      return
    }
    let side = maxSide
    // Lấy FILE của ảnh rồi thu nhỏ thẳng từ file, không nạp ảnh cỡ gốc vào bộ
    // nhớ (F-11). File tạm chỉ dùng được bên trong khối này.
    item.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, error in
      let output: Any
      if let url = url, let data = PhotoPickerChannel.thumbnailData(from: url, maxSide: side) {
        output = FlutterStandardTypedData(bytes: data)
      } else {
        output = FlutterError(code: "load_failed", message: error?.localizedDescription ?? "Cannot load image", details: nil)
      }
      // Kết quả phải trả về trên luồng chính.
      DispatchQueue.main.async { reply(output) }
    }
  }

  /// Đọc ảnh từ file, thu nhỏ để cạnh dài tối đa [maxSide], rồi mã hóa JPEG.
  ///
  /// Dùng ImageIO (`CGImageSourceCreateThumbnailAtIndex`) nên ảnh cỡ gốc KHÔNG
  /// bao giờ được giải mã đầy đủ vào bộ nhớ: ảnh 48 MP hay ảnh toàn cảnh vẫn
  /// chỉ tốn bộ nhớ của ảnh 2048 điểm (F-11). `kCGImageSourceCreateThumbnailWithTransform`
  /// xoay ảnh theo EXIF, nên ảnh chụp dọc không bị nằm ngang.
  ///
  /// Ảnh có nền trong suốt (PNG, ảnh chụp màn hình) được đặt lên nền TRẮNG
  /// trước khi mã hóa JPEG. JPEG không có kênh trong suốt, nếu không đặt nền thì
  /// phần trong suốt thành màu đen (F-33).
  private static func thumbnailData(from url: URL, maxSide: CGFloat) -> Data? {
    let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
    guard let source = CGImageSourceCreateWithURL(url as CFURL, sourceOptions) else { return nil }
    let thumbOptions =
      [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceShouldCacheImmediately: true,
        kCGImageSourceThumbnailMaxPixelSize: Int(maxSide),
      ] as CFDictionary
    guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbOptions) else { return nil }
    let width = CGFloat(cg.width)
    let height = CGFloat(cg.height)
    guard width > 0, height > 0 else { return nil }

    let format = UIGraphicsImageRendererFormat.default()
    format.scale = 1
    format.opaque = true
    let size = CGSize(width: width, height: height)
    let rendered = UIGraphicsImageRenderer(size: size, format: format).image { context in
      UIColor.white.setFill()
      context.fill(CGRect(origin: .zero, size: size))
      UIImage(cgImage: cg).draw(in: CGRect(origin: .zero, size: size))
    }
    return rendered.jpegData(compressionQuality: 0.92)
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap { $0.windows }.first { $0.isKeyWindow } ?? scenes.first?.windows.first
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
