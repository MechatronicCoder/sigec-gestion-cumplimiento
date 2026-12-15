import axios from "axios";

// Por defecto la API esta en el mismo dominio que el frontend (Nginx reparte las
// rutas). VITE_API_URL solo hace falta al abrir directamente el servidor de Vite.
const BASE_URL = import.meta.env.VITE_API_URL ?? "";

const api = axios.create({
  baseURL: BASE_URL,
  withCredentials: true, // envia y recibe cookies de sesion (laravel-session, XSRF-TOKEN)
  xsrfCookieName: "XSRF-TOKEN",
  xsrfHeaderName: "X-XSRF-TOKEN",
  headers: {
    Accept: "application/json",
  },
});

export default api;
