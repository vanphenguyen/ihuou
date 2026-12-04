import 'dart:io';

/// Xóa một file tạm, không bao giờ ném lỗi (F-19).
///
/// File sao lưu (có thể kèm ảnh đại diện), file chia sẻ thời khóa biểu, PDF và
/// ảnh xuất đều được ghi vào thư mục tạm trước khi mở bảng chia sẻ của iPhone.
/// Nếu không xóa thì chúng nằm lại trong máy, chứa dữ liệu của học sinh (BRD
/// 8.4). Gọi hàm này trong `finally` sau khi bảng chia sẻ đóng.
///
/// Không xóa được (file đã mất, hệ thống từ chối) thì bỏ qua: thư mục tạm do hệ
/// điều hành dọn, và việc xóa không được làm hỏng thao tác chia sẻ vừa xong.
Future<void> deleteTempFile(File? file) async {
  if (file == null) return;
  try {
    if (await file.exists()) await file.delete();
  } catch (_) {
    // Bỏ qua.
  }
}
