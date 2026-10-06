// Configuración de Supabase para Forxa.
// Chave pública (anon): pódese ver sen problema, os permisos (RLS) protexen os datos.
// NUNCA poñas aquí a chave "service_role" (secret).
window.FORXA_CONFIG = {
  url: "https://ofupwqrzbtzykvnyocue.supabase.co",
  key: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9mdXB3cXJ6YnR6eWt2bnlvY3VlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODYwNzIxNjUsImV4cCI6MjEwMTY0ODE2NX0.6xoNzNE1THIBMeEempQGKIyuqaU6zsDa7F_a4glb_bg",
  table: "fx_projects",
  bucket: "forxa",
  quotaMB: 50,    // espazo máximo total para as imaxes de cada persoa
  maxPx: 1600,    // as imaxes redúcense a este lado máximo antes de subir
  maxFileMB: 2    // ficheiros maiores non se soben (quedan só no dispositivo)
};
