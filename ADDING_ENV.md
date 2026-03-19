# Hướng dẫn thêm ENV mới

Ví dụ dưới đây thêm biến `API_URL`.

---

## Bước 1 — `src/index.html`

Thêm placeholder `${TÊN_BIẾN}` vào block `__APP_CONFIG__`:

```html
<script>
  window.__APP_CONFIG__ = {
    bffLogin: '${BFF_LOGIN}',
    apiUrl: '${API_URL}'    <!-- thêm dòng này -->
  }
</script>
```

---

## Bước 2 — `src/window.d.ts`

Khai báo type cho property mới:

```ts
interface Window {
  __APP_CONFIG__: {
    bffLogin: string;
    apiUrl: string;   // thêm dòng này
    [key: string]: unknown;
  };
}
```

---

## Bước 3 — `src/app/environments/environment.prod.ts`

Destructure và export giá trị:

```ts
const { bffLogin, apiUrl } = window.__APP_CONFIG__;

export const environment = {
  production: true,
  bffLogin,
  apiUrl,   // thêm dòng này
};
```

---

## Bước 4 — `src/app/environments/environment.ts`

Thêm giá trị mặc định cho môi trường local (`ng serve`):

```ts
export const environment = {
  production: false,
  bffLogin: 'http://localhost:3000/bff',
  apiUrl: 'http://localhost:4000',   // thêm dòng này
};
```

---

## Bước 5 — `entrypoint-cmd.sh`

Thêm tên biến vào danh sách `envsubst`:

```sh
# Trước:
envsubst '${BFF_LOGIN}' < ...

# Sau:
envsubst '${BFF_LOGIN} ${API_URL}' < ...
```

> ⚠️ **Quan trọng:** Phải liệt kê rõ từng biến. Nếu để trống, `envsubst` sẽ
> replace tất cả `$VAR` trong file, bao gồm cả những ký tự không mong muốn.

---

## Bước 6 — `Dockerfile`

Khai báo giá trị ENV mặc định (dùng cho dev / khi không truyền `-e`):

```dockerfile
ENV BFF_LOGIN=http://localhost:3000/bff
ENV API_URL=http://localhost:4000    # thêm dòng này
```

---

## Kiểm tra

```bash
# Build image
docker build -t config-env .

# Chạy với giá trị production
docker run -p 8080:80 \
  -e BFF_LOGIN=https://api.prod.com/bff \
  -e API_URL=https://api.prod.com \
  config-env
```

Mở `http://localhost:8080` và kiểm tra trong DevTools Console:

```js
window.__APP_CONFIG__
// { bffLogin: 'https://api.prod.com/bff', apiUrl: 'https://api.prod.com' }
```
