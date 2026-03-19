export {};

declare global {
  interface Window {
    __APP_CONFIG__: {
      bffLogin: string;
      [key: string]: unknown;
    };
  }
}
