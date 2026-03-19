# ─── Stage 1: Build ───────────────────────────────────────────────────────────
# Dùng node:20-alpine để build Angular app thành các file tĩnh (HTML/CSS/JS).
# Stage này sẽ bị loại bỏ hoàn toàn trong image cuối, chỉ giữ lại output.
FROM node:20-alpine AS builder

WORKDIR /app

# Cài dependencies trước (tận dụng Docker layer cache: chỉ re-install khi package.json thay đổi)
COPY package*.json ./
RUN npm ci

# Copy toàn bộ source và build production bundle
COPY . .
RUN npm run build -- --configuration production

# ─── Stage 2: Serve ───────────────────────────────────────────────────────────
# Image cuối chỉ chứa nginx + built files, không có Node.js hay source code.
FROM nginx:1.27-alpine

WORKDIR /app

# Lưu build output vào /app/html.template — đây là bản GỐC, không bao giờ bị sửa.
# File index.html trong này chứa các placeholder dạng ${BFF_LOGIN} chưa được replace.
COPY --from=builder /app/dist/config-env/browser /app/html.template

# Script 40-env-replace.sh sẽ được nginx image tự động chạy (theo thứ tự số prefix)
# TRƯỚC KHI nginx start — không cần khai báo ENTRYPOINT thủ công.
# Prefix "40-" đảm bảo script chạy SAU các script mặc định của nginx (10-, 20-, 30-).
COPY entrypoint-cmd.sh /docker-entrypoint.d/40-env-replace.sh
RUN chmod +x /docker-entrypoint.d/40-env-replace.sh

# Giá trị ENV mặc định cho môi trường DEV (local).
# Khi deploy production, override bằng:
#   docker run -e BFF_LOGIN=https://api.prod.com <image>
#   hoặc khai báo trong docker-compose.yml / k8s ConfigMap / Secret
ENV BFF_LOGIN=http://localhost:3000/bff

EXPOSE 80
