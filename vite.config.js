import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

// In development the browser talks to http://localhost:5173 and Vite forwards
// every "/api/..." request to the backend, so no CORS setup is needed locally.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: { "/api": { target: "http://127.0.0.1:5000", changeOrigin: true } }
  }
});
