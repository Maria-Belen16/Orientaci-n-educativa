-- Políticas de Row Level Security (RLS) para la aplicación de Orientación Educativa
-- Ejecutar en el SQL Editor de Supabase

-- Habilitar RLS en todas las tablas
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE justifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;

-- Políticas para tabla users
-- Los usuarios pueden ver su propio perfil por correo
CREATE POLICY "Users can view own profile" ON users
FOR SELECT USING (email = auth.email());

-- Los usuarios pueden registrarse como alumnos
CREATE POLICY "Users can register self as usuario" ON users
FOR INSERT WITH CHECK (
  auth.email() = email AND
  role = 'usuario'
);

-- Los usuarios pueden actualizar su propio perfil
CREATE POLICY "Users can update own profile" ON users
FOR UPDATE USING (email = auth.email())
WITH CHECK (email = auth.email());

-- Los administradores pueden ver todos los usuarios
CREATE POLICY "Admins can view all users" ON users
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role = 'administrador'
  )
);

-- Los administradores pueden insertar/actualizar usuarios
CREATE POLICY "Admins can manage users" ON users
FOR ALL USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role = 'administrador'
  )
);

-- Políticas para tabla students
-- Los orientadores pueden ver todos los estudiantes
CREATE POLICY "Orientators can view all students" ON students
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Los orientadores pueden gestionar estudiantes
CREATE POLICY "Orientators can manage students" ON students
FOR ALL USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Políticas para tabla reports
-- Los orientadores pueden ver todos los reportes
CREATE POLICY "Orientators can view all reports" ON reports
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Los orientadores pueden crear reportes
CREATE POLICY "Orientators can create reports" ON reports
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Los orientadores pueden actualizar sus propios reportes
CREATE POLICY "Orientators can update own reports" ON reports
FOR UPDATE USING (
  orientador_id::text = auth.uid()::text OR
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role = 'administrador'
  )
);

-- Políticas para tabla announcements
-- Todos los usuarios autenticados pueden ver anuncios
CREATE POLICY "All authenticated users can view announcements" ON announcements
FOR SELECT USING (auth.role() = 'authenticated');

-- Los orientadores y administradores pueden crear anuncios
CREATE POLICY "Orientators and admins can create announcements" ON announcements
FOR INSERT WITH CHECK (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Políticas para tabla justifications
-- Los orientadores pueden ver todas las justificaciones
CREATE POLICY "Orientators can view all justifications" ON justifications
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Los orientadores pueden gestionar justificaciones
CREATE POLICY "Orientators can manage justifications" ON justifications
FOR ALL USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Políticas para tabla appointments
-- Los orientadores pueden ver todas las citas
CREATE POLICY "Orientators can view all appointments" ON appointments
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Los orientadores pueden gestionar citas
CREATE POLICY "Orientators can manage appointments" ON appointments
FOR ALL USING (
  EXISTS (
    SELECT 1 FROM users u
    WHERE u.id::text = auth.uid()::text
    AND u.role IN ('orientador', 'administrador')
  )
);

-- Crear usuario administrador por defecto
-- IMPORTANTE: Cambia el email y contraseña antes de ejecutar
-- Para crear el usuario administrador, ejecuta esto en el SQL Editor de Supabase:

-- 1. Primero crear el usuario en auth.users (esto normalmente se hace desde la app)
-- 2. Luego insertar en la tabla users

-- Usuario administrador por defecto:
INSERT INTO users (email, role, name, phone, address)
VALUES ('admin@escuela.com', 'administrador', 'Administrador del Sistema', '', '')
ON CONFLICT (email) DO NOTHING;