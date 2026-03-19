#!/bin/sh
# Script này được nginx image tự động gọi khi container start (qua /docker-entrypoint.d/).
# Mục đích: inject biến môi trường runtime vào index.html trước khi nginx bắt đầu serve.
set -e

# Thư mục chứa bản gốc build (không bao giờ bị sửa — dùng làm nguồn mỗi lần restart)
TEMPLATE_DIR="/app/html.template"

# Thư mục nginx dùng để serve (được tạo mới mỗi lần container start/restart)
SERVE_DIR="/usr/share/nginx/html"

echo "[40-env-replace] Restoring files from template..."
# Xóa và tạo lại SERVE_DIR từ TEMPLATE_DIR mỗi lần start.
# Đảm bảo các placeholder ${VAR} luôn còn nguyên trước bước replace.
rm -rf "${SERVE_DIR}"
cp -r "${TEMPLATE_DIR}" "${SERVE_DIR}"

echo "[40-env-replace] Injecting environment variables into index.html..."
# envsubst đọc index.html, thay thế các ${VAR} bằng giá trị biến môi trường thực tế,
# rồi ghi ra file tạm trước khi replace file gốc (tránh lỗi đọc/ghi cùng lúc).
#
# ⚠️  Chỉ liệt kê đúng các biến cần replace (VD: '${BFF_LOGIN}').
#     Nếu để trống, envsubst sẽ replace TẤT CẢ $VAR trong file, có thể gây lỗi ngoài ý muốn.
#     Khi thêm biến mới vào index.html, nhớ bổ sung vào dòng envsubst bên dưới.
envsubst '${BFF_LOGIN}' < "${SERVE_DIR}/index.html" > "${SERVE_DIR}/index.html.tmp"
mv "${SERVE_DIR}/index.html.tmp" "${SERVE_DIR}/index.html"

echo "[40-env-replace] Done. Handing off to nginx..."
