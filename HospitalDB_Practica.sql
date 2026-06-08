use master

go

if exists (select name from sys.databases where name = 'HospitalDB')
begin
    alter database HospitalDB set single_user with rollback immediate
    drop database HospitalDB
end

go

-- Crear y usar la base de datos
create database HospitalDB

go

--Mostrar todas las bases de datos
select * from sys.databases

go

--Seleccionar HospitalDB para trabajar
use HospitalDB

go

--Crear la tabla Pacientes
create table Pacientes(
id_paciente int identity(1,1) constraint PK_paciente primary key,
nombres nvarchar(60) not null,
apellido nvarchar(60) not null,
cedula nvarchar(14) not null constraint U_cedula_paciente unique, -- formato nicaragüense: 3 municipio + 6 fecha + 4 correlativo + 1 letra
correo nvarchar(100) not null constraint U_correo_paciente unique,
edad int null constraint CHK_edad_paciente check(edad >= 0),
is_active bit not null constraint DF_is_active_pacientes default 1,
created_at datetime not null constraint DF_created_at_paciente default getdate(),
updated_at datetime null,
deleted_at datetime null
);

go

--crear la tabla especialidades
create table Especialidades(
id_especialidad int identity(1,1) constraint PK_especialidad primary key,
nombre_especialidad nvarchar(50) not null,
descripcion nvarchar(max) null,
created_at datetime not null constraint DF_created_at_especialidad default getdate(),
updated_at datetime null,
deleted_at datetime null
);

go

--Crear la tabla de Medicos
create table Medicos(
id_medico int identity(1,1) constraint PK_medicos primary key,
nombres nvarchar(60) not null,
apellidos nvarchar(60) not null,
cedula nvarchar(14) not null constraint U_cedula_medico unique, -- formato nicaragüense: 3 municipio + 6 fecha + 4 correlativo + 1 letra
correo nvarchar(100) not null constraint U_correo_medico unique,
id_especialidad int not null constraint FK_especialidad_medico foreign key (id_especialidad) references Especialidades(id_especialidad),
salario decimal(10,2) not null constraint CHK_salario_medico check(salario > 0),
fecha_nacimiento date not null,
created_at datetime not null constraint DF_created_at_medico default getdate(),
updated_at datetime null,
deleted_at datetime null
);

go

-- crear la tabla citas
create table Citas(
id_cita int identity(1,1) constraint PK_cita primary key,
fecha datetime not null,
id_paciente int not null constraint FK_paciente_cita foreign key (id_paciente) references Pacientes(id_paciente),
id_medico int not null constraint FK_medico_cita foreign key(id_medico) references Medicos(id_medico),
created_at datetime not null constraint DF_created_at_cita default getdate(),
updated_at datetime null,
deleted_at datetime null
);

go

-- crear la tabla habitaciones
create table Habitaciones(
id_habitacion int identity(1,1) constraint PK_habitacion primary key,
numero_habitacion nvarchar(5) not null constraint U_numero_habitacion unique,
id_paciente int null constraint FK_paciente_habitacion foreign key (id_paciente) references Pacientes(id_paciente),
created_at datetime not null constraint DF_created_at_habitaciones default getdate(),
updated_at datetime null,
deleted_at datetime null
);

go

-- crear la tabla tratamientos
create table Tratamientos(
id_tratamiento int identity(1,1) constraint PK_tratamiento primary key,
id_paciente int not null constraint FK_paciente_tratamientos foreign key (id_paciente) references Pacientes(id_paciente),
descripcion nvarchar(max) not null,
estado_tratamiento nvarchar(20) not null constraint DF_estado_tratamiento default 'Activo',
created_at datetime not null constraint DF_created_at_tratamiento default getdate(),
updated_at datetime null,
deleted_at datetime null
);

go

-- crear la tabla medicamento
create table Medicamentos(
id_medicamento int identity(1,1) constraint PK_medicamento primary key,
nombre_medicamento nvarchar(50) not null,
id_tratamiento int not null constraint FK_tratamientos_medicamentos foreign key (id_tratamiento) references Tratamientos(id_tratamiento),
stock int not null constraint DF_stock_medicamento default 0,
fecha_vencimiento date null,
created_at datetime not null constraint DF_created_at_medicamento default getdate(),
updated_at datetime null,
deleted_at datetime null
);

go

/* ALTERS */

-- Validar formato de cédula nicaragüense: 14 caracteres sin guiones, 13 números y una letra al final.
alter table Pacientes
add constraint CHK_cedula_paciente_formato check (
    len(cedula) = 14
    and cedula like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][A-Z]'
);

go

alter table Medicos
add constraint CHK_cedula_medico_formato check (
    len(cedula) = 14
    and cedula like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][A-Z]'
);

go

-- Agregar columna teléfono a Pacientes.
alter table Pacientes
add telefono nvarchar(15) null;

go

-- Agregar columna dirección a Pacientes.
alter table Pacientes
add direccion nvarchar(150) null;

go

-- Agregar columna género.
alter table Pacientes
add genero nvarchar(20) null;

go

-- Agregar columna tipo_sangre.
alter table Pacientes
add tipo_sangre nvarchar(5) null;

go

-- Agregar columna fecha_nacimiento.
alter table Pacientes
add fecha_nacimiento date null;

go

-- Modificar tamaño del campo nombre.
alter table Pacientes
alter column nombres nvarchar(100) not null;

go

-- Modificar tamaño del campo dirección.
alter table Pacientes
alter column direccion nvarchar(200) null;

go

-- Agregar columna experiencia a Médicos.
alter table Medicos
add experiencia int null;

go

-- Agregar columna turno.
alter table Medicos
add turno nvarchar(30) null;

go

-- Agregar columna observaciones.
alter table Medicos
add observaciones nvarchar(max) null;

go

-- Eliminar columna observaciones.
alter table Medicos
drop column observaciones;

go

-- Agregar columna estado a Citas.
alter table Citas
add estado nvarchar(30) null;

go

-- Agregar columna costo_consulta.
alter table Citas
add costo_consulta decimal(10,2) null;

go

-- Modificar tipo de dato del costo.
alter table Citas
alter column costo_consulta decimal(12,2) null;

go

-- Agregar columna disponibilidad a Habitaciones.
alter table Habitaciones
add disponibilidad bit null;

go

/* DROP */

-- 1. Eliminar una tabla temporal.
create table TempPrueba (id int, nombre nvarchar(50));
drop table TempPrueba;

go

-- 2. Eliminar una restricción CHECK.
alter table Pacientes
drop constraint CHK_edad_paciente;

go

-- La volvemos a agregar para no romper la integridad.
alter table Pacientes
add constraint CHK_edad_paciente check(edad >= 0);

go

-- 3. Eliminar una restricción UNIQUE.
alter table Pacientes
drop constraint U_cedula_paciente;

go

-- La volvemos a agregar para no romper la integridad.
alter table Pacientes
add constraint U_cedula_paciente unique (cedula);

go

-- 4. Eliminar una columna.
alter table Medicos
drop column turno;

go

-- 5. Eliminar una tabla de pruebas.
create table TablaPrueba (id int, descripcion nvarchar(100));
drop table TablaPrueba;

go

-- 6. Crear y eliminar una tabla Auditoria.
create table Auditoria(
id_auditoria int identity(1,1) primary key,
accion nvarchar(50),
fecha datetime default getdate()
);

drop table Auditoria;

go

-- 7. Crear y eliminar una tabla Logs.
create table Logs(
id_log int identity(1,1) primary key,
mensaje nvarchar(max),
fecha datetime default getdate()
);

drop table Logs;

go

-- 8. Eliminar una FOREIGN KEY.
alter table Medicamentos
drop constraint FK_tratamientos_medicamentos;

go

-- La volvemos a agregar para mantener integridad.
alter table Medicamentos
add constraint FK_tratamientos_medicamentos foreign key (id_tratamiento) references Tratamientos(id_tratamiento);

go

-- 9. Eliminar una tabla MedicamentosPrueba.
create table MedicamentosPrueba (id int, nombre nvarchar(50));
drop table MedicamentosPrueba;

go

-- 10. Eliminar una base de datos de pruebas.
use master

go

if exists (select name from sys.databases where name = 'HospitalDBPrueba')
begin
    alter database HospitalDBPrueba set single_user with rollback immediate
    drop database HospitalDBPrueba
end

go

create database HospitalDBPrueba

go

alter database HospitalDBPrueba set single_user with rollback immediate

go

drop database HospitalDBPrueba

go

use HospitalDB

go

-- La columna turno se vuelve a crear porque el módulo UPDATE pide actualizar turno.
alter table Medicos
add turno nvarchar(30) null;

go

/* INSERT */

-- 1. Insertar 5 especialidades médicas.
insert into Especialidades (nombre_especialidad, descripcion) values
('Cardiología', 'Especialidad enfocada en el corazón y sistema circulatorio'),
('Neurología', 'Especialidad del sistema nervioso central y periférico'),
('Pediatría', 'Atención médica a niños y adolescentes'),
('Dermatología', 'Diagnóstico y tratamiento de enfermedades de la piel'),
('Traumatología', 'Tratamiento de lesiones del sistema musculoesquelético');

go

-- 2. Insertar 10 médicos.
insert into Medicos (nombres, apellidos, cedula, correo, id_especialidad, salario, fecha_nacimiento, experiencia) values
('Carlos', 'Martínez', '0010101800001K', 'carlos.martinez@hospital.com', 1, 45000.00, '1980-01-01', 15),
('Ana', 'López', '0011502850002F', 'ana.lopez@hospital.com', 2, 47000.00, '1985-02-15', 10),
('Roberto', 'García', '0012003900003G', 'roberto.garcia@hospital.com', 3, 40000.00, '1990-03-20', 5),
('María', 'Hernández', '0010501750004H', 'maria.hernandez@hospital.com', 4, 43000.00, '1975-01-05', 20),
('José', 'Pérez', '0011204880005J', 'jose.perez@hospital.com', 5, 42000.00, '1988-04-12', 8),
('Laura', 'Rodríguez', '0013006920006L', 'laura.rodriguez@hospital.com', 1, 46000.00, '1992-06-30', 7),
('Miguel', 'Sánchez', '0011805770007M', 'miguel.sanchez@hospital.com', 2, 48000.00, '1977-05-18', 18),
('Patricia', 'Ramírez', '0012509830008P', 'patricia.ramirez@hospital.com', 3, 41000.00, '1983-09-25', 12),
('Fernando', 'Torres', '0010801860009F', 'fernando.torres@hospital.com', 4, 44000.00, '1986-01-08', 9),
('Gabriela', 'Flores', '0011402910010G', 'gabriela.flores@hospital.com', 5, 43500.00, '1991-02-14', 6);

go

-- 3. Insertar 20 pacientes.
insert into Pacientes (nombres, apellido, cedula, correo, edad, fecha_nacimiento, telefono, direccion, genero, tipo_sangre) values
('Juan', 'Ruiz', '0010101901001A', 'juan.ruiz@mail.com', 36, '1990-01-01', '88001001', 'Managua', 'Masculino', 'O+'),
('Sofía', 'Mendez', '0010202911002B', 'sofia.mendez@mail.com', 35, '1991-02-02', '88001002', 'León', 'Femenino', 'A+'),
('Diego', 'Castro', '0010303921003C', 'diego.castro@mail.com', 34, '1992-03-03', '88001003', 'Granada', 'Masculino', 'B+'),
('Valeria', 'Jiménez', '0010404931004D', 'valeria.jimenez@mail.com', 33, '1993-04-04', '88001004', 'Masaya', 'Femenino', 'AB+'),
('Andrés', 'Morales', '0010505941005E', 'andres.morales@mail.com', 32, '1994-05-05', '88001005', 'Estelí', 'Masculino', 'O-'),
('Camila', 'Ortega', '0010606951006F', 'camila.ortega@mail.com', 31, '1995-06-06', '88001006', 'Chinandega', 'Femenino', 'A-'),
('Luis', 'Vargas', '0010707961007G', 'luis.vargas@mail.com', 30, '1996-07-07', '88001007', 'Matagalpa', 'Masculino', 'B-'),
('Isabella', 'Ríos', '0010808971008H', 'isabella.rios@mail.com', 29, '1997-08-08', '88001008', 'Jinotepe', 'Femenino', 'AB-'),
('Sebastián', 'Reyes', '0010909981009I', 'sebastian.reyes@mail.com', 28, '1998-09-09', '88001009', 'Rivas', 'Masculino', 'O+'),
('Natalia', 'Cruz', '0011010991010J', 'natalia.cruz@mail.com', 27, '1999-10-10', '88001010', 'Bluefields', 'Femenino', 'A+'),
('Mateo', 'Guerrero', '0011111001011K', 'mateo.guerrero@mail.com', 26, '2000-11-11', '88001011', 'Ocotal', 'Masculino', 'B+'),
('Valentina', 'Aguilar', '0011202011012L', 'valentina.aguilar@mail.com', 25, '2001-12-02', '88001012', 'Somoto', 'Femenino', 'O+'),
('Emilio', 'Navarro', '0011303021013M', 'emilio.navarro@mail.com', 24, '2002-03-13', '88001013', 'Boaco', 'Masculino', 'A+'),
('Renata', 'Vega', '0011404031014N', 'renata.vega@mail.com', 23, '2003-04-14', '88001014', 'Juigalpa', 'Femenino', 'B+'),
('Santiago', 'Medina', '0011505041015O', 'santiago.medina@mail.com', 22, '2004-05-15', '88001015', 'Managua', 'Masculino', 'AB+'),
('Lucía', 'Cabrera', '0011606051016P', 'lucia.cabrera@mail.com', 21, '2005-06-16', '88001016', 'León', 'Femenino', 'O-'),
('Tomás', 'Fuentes', '0011707061017Q', 'tomas.fuentes@mail.com', 20, '2006-07-17', '88001017', 'Granada', 'Masculino', 'A-'),
('Daniela', 'Ibarra', '0011808071018R', 'daniela.ibarra@mail.com', 19, '2007-08-18', '88001018', 'Masaya', 'Femenino', 'B-'),
('Nicolás', 'Palacios', '0011909081019S', 'nicolas.palacios@mail.com', 18, '2008-09-19', '88001019', 'Estelí', 'Masculino', 'AB-'),
('Mariana', 'Espinoza', '0012010091020T', 'mariana.espinoza@mail.com', 17, '2009-10-20', '88001020', 'Chinandega', 'Femenino', 'O+');

go

-- 4. Insertar 15 citas.
insert into Citas (fecha, id_paciente, id_medico, estado, costo_consulta) values
('2026-06-01 08:00', 1, 1, 'Completada', 500.00),
('2026-06-02 09:00', 2, 2, 'Completada', 600.00),
('2026-06-03 10:00', 3, 3, 'Cancelada', 400.00),
('2026-06-04 11:00', 4, 4, 'Completada', 550.00),
('2026-06-05 08:30', 5, 5, 'Pendiente', 480.00),
('2026-06-06 09:30', 6, 6, 'Completada', 520.00),
('2026-06-07 10:30', 7, 7, 'Cancelada', 600.00),
('2026-06-08 11:30', 8, 8, 'Completada', 470.00),
('2026-06-09 08:00', 9, 9, 'Pendiente', 510.00),
('2026-06-10 09:00', 10, 10, 'Completada', 530.00),
('2026-06-11 10:00', 11, 1, 'Pendiente', 500.00),
('2026-06-12 11:00', 12, 2, 'Completada', 600.00),
('2026-06-13 08:30', 13, 3, 'Cancelada', 400.00),
('2026-06-14 09:30', 14, 4, 'Completada', 550.00),
('2026-06-15 10:30', 15, 5, 'Pendiente', 480.00);

go

-- 5. Insertar 10 habitaciones.
insert into Habitaciones (numero_habitacion, id_paciente, disponibilidad) values
('H001', 1, 0),
('H002', 2, 0),
('H003', 3, 0),
('H004', 4, 0),
('H005', 5, 0),
('H006', null, 1),
('H007', null, 1),
('H008', null, 1),
('H009', null, 1),
('H010', null, 1);

go

-- 6. Insertar 10 tratamientos.
insert into Tratamientos (id_paciente, descripcion, estado_tratamiento) values
(1, 'Tratamiento cardiovascular con medicación antihipertensiva', 'Activo'),
(2, 'Terapia neurológica con seguimiento mensual', 'Activo'),
(3, 'Control pediátrico y vacunación', 'Activo'),
(4, 'Tratamiento dermatológico con cremas y antibióticos', 'Activo'),
(5, 'Rehabilitación física por fractura de tobillo', 'Activo'),
(6, 'Tratamiento de arritmia con betabloqueadores', 'Activo'),
(7, 'Control de migraña crónica', 'Activo'),
(8, 'Seguimiento posoperatorio pediátrico', 'Activo'),
(9, 'Tratamiento de psoriasis moderada', 'Activo'),
(10, 'Fisioterapia por lesión de rodilla', 'Activo');

go

-- 7. Insertar 20 medicamentos.
insert into Medicamentos (nombre_medicamento, id_tratamiento, stock, fecha_vencimiento) values
('Enalapril 10mg', 1, 50, '2027-01-01'),
('Aspirina 100mg', 1, 80, '2027-02-01'),
('Carbamazepina 200mg', 2, 40, '2027-03-01'),
('Vitamina D3', 3, 100, '2027-04-01'),
('Clotrimazol crema', 4, 60, '2027-05-01'),
('Ibuprofeno 400mg', 5, 70, '2027-06-01'),
('Calcio 500mg', 5, 90, '2027-07-01'),
('Propranolol 40mg', 6, 55, '2027-08-01'),
('Sumatriptán 50mg', 7, 30, '2027-09-01'),
('Paracetamol 500mg', 8, 120, '2027-10-01'),
('Betametasona crema', 9, 45, '2027-11-01'),
('Diclofenaco 50mg', 10, 65, '2027-12-01'),
('Omeprazol 20mg', 1, 85, '2025-01-01'),
('Metformina 500mg', 2, 75, '2027-01-15'),
('Amoxicilina 500mg', 4, 95, '2025-02-01'),
('Loratadina 10mg', 9, 110, '2027-03-15'),
('Metoclopramida 10mg', 7, 35, '2027-04-15'),
('Prednisona 5mg', 6, 50, '2027-05-15'),
('Ciprofloxacino 500mg', 3, 60, '2027-06-15'),
('Ranitidina 150mg', 10, 40, '2027-07-15');

go

-- 8. Insertar pacientes con todos los campos.
insert into Pacientes (nombres, apellido, cedula, correo, edad, fecha_nacimiento, telefono, direccion, genero, tipo_sangre) values
('Roberto', 'Alvarado', '0010101852001A', 'roberto.alvarado@mail.com', 41, '1985-01-01', '89990001', 'Av. Central 100, Managua', 'Masculino', 'O+'),
('Carmen', 'Bonilla', '0010202862002B', 'carmen.bonilla@mail.com', 40, '1986-02-02', '89990002', 'Calle Norte 200, León', 'Femenino', 'A+');

go

-- 9. Insertar médicos especialistas.
insert into Medicos (nombres, apellidos, cedula, correo, id_especialidad, salario, fecha_nacimiento, experiencia) values
('Alejandro', 'Castillo', '0010101709001A', 'alejandro.castillo@hospital.com', 1, 55000.00, '1970-01-01', 25),
('Beatriz', 'Delgado', '0010202759002B', 'beatriz.delgado@hospital.com', 2, 57000.00, '1975-02-02', 22);

go

-- 10. Insertar citas con fecha actual.
insert into Citas (fecha, id_paciente, id_medico, estado, costo_consulta) values
(getdate(), 1, 1, 'Pendiente', 500.00),
(getdate(), 2, 2, 'Pendiente', 600.00);

go

-- 11. Insertar citas futuras.
insert into Citas (fecha, id_paciente, id_medico, estado, costo_consulta) values
(dateadd(day, 7, getdate()), 3, 3, 'Pendiente', 400.00),
(dateadd(day, 14, getdate()), 4, 4, 'Pendiente', 550.00);

go

-- 12. Insertar habitaciones ocupadas.
insert into Habitaciones (numero_habitacion, id_paciente, disponibilidad) values
('H011', 11, 0),
('H012', 12, 0);

go

-- 13. Insertar habitaciones disponibles.
insert into Habitaciones (numero_habitacion, id_paciente, disponibilidad) values
('H013', null, 1),
('H014', null, 1);

go

-- 14. Insertar tratamientos activos.
insert into Tratamientos (id_paciente, descripcion, estado_tratamiento) values
(11, 'Control de hipertensión arterial en curso', 'Activo'),
(12, 'Seguimiento neurológico activo', 'Activo');

go

-- 15. Insertar tratamientos finalizados.
insert into Tratamientos (id_paciente, descripcion, estado_tratamiento) values
(13, 'Tratamiento de acné completado', 'Finalizado'),
(14, 'Rehabilitación de hombro finalizada', 'Finalizado');

go

/* UPDATE */

-- 1. Actualizar teléfono de un paciente.
update Pacientes
set telefono = '87654321',
    updated_at = getdate()
where id_paciente = 1;

-- 2. Actualizar dirección de un paciente.
update Pacientes
set direccion = 'Colonia Centro América, Managua',
    updated_at = getdate()
where id_paciente = 2;

-- 3. Actualizar salario de un médico.
update Medicos
set salario = 50000.00,
    updated_at = getdate()
where id_medico = 1;

-- 4. Actualizar turno de un médico.
update Medicos
set turno = 'Nocturno',
    updated_at = getdate()
where id_medico = 2;

-- 5. Cambiar estado de una cita.
update Citas
set estado = 'Cancelada',
    updated_at = getdate()
where id_cita = 3;

-- 6. Actualizar costo de consulta.
update Citas
set costo_consulta = 750.00,
    updated_at = getdate()
where id_cita = 1;

-- 7. Actualizar nombre de especialidad.
update Especialidades
set nombre_especialidad = 'Cardiología Clínica',
    updated_at = getdate()
where id_especialidad = 1;

-- 8. Actualizar disponibilidad de habitación.
update Habitaciones
set disponibilidad = 1,
    id_paciente = null,
    updated_at = getdate()
where id_habitacion = 1;

-- 9. Actualizar tratamiento activo.
update Tratamientos
set descripcion = 'Tratamiento cardiovascular con medicación ajustada',
    estado_tratamiento = 'Activo',
    updated_at = getdate()
where id_tratamiento = 1;

-- 10. Actualizar medicamento.
update Medicamentos
set stock = 100,
    updated_at = getdate()
where id_medicamento = 1;

-- 11. Actualizar correo de paciente.
update Pacientes
set correo = 'juan.ruiz.nuevo@mail.com',
    updated_at = getdate()
where id_paciente = 1;

-- 12. Actualizar correo de médico.
update Medicos
set correo = 'carlos.martinez.nuevo@hospital.com',
    updated_at = getdate()
where id_medico = 1;

-- 13. Actualizar fecha de cita.
update Citas
set fecha = dateadd(day, 3, getdate()),
    updated_at = getdate()
where id_cita = 2;

-- 14. Actualizar experiencia del médico.
update Medicos
set experiencia = 16,
    updated_at = getdate()
where id_medico = 1;

-- 15. Actualizar tipo de sangre.
update Pacientes
set tipo_sangre = 'AB+',
    updated_at = getdate()
where id_paciente = 3;

go

/* DELETE */

-- 1. Eliminar un paciente específico.
delete from Pacientes
where id_paciente = 20;

-- 2. Eliminar una cita.
delete from Citas
where id_cita = 15;

-- 3. Eliminar un medicamento.
delete from Medicamentos
where id_medicamento = 20;

-- 4. Eliminar una habitación.
delete from Habitaciones
where numero_habitacion = 'H014';

-- 5. Eliminar un tratamiento.
delete from Tratamientos
where id_tratamiento = 14;

-- 6. Eliminar citas canceladas.
delete from Citas
where estado = 'Cancelada';

-- 7. Eliminar pacientes sin citas, tratamientos ni habitaciones.
delete from Pacientes
where not exists (select 1 from Citas c where c.id_paciente = Pacientes.id_paciente)
  and not exists (select 1 from Tratamientos t where t.id_paciente = Pacientes.id_paciente)
  and not exists (select 1 from Habitaciones h where h.id_paciente = Pacientes.id_paciente);

-- 8. Eliminar habitaciones vacías.
delete from Habitaciones
where disponibilidad = 1
  and id_paciente is null;

-- 9. Eliminar medicamentos vencidos.
delete from Medicamentos
where fecha_vencimiento < cast(getdate() as date);

-- 10. Eliminar registros de prueba.
delete from Medicos
where cedula in ('0010101709001A', '0010202759002B');

go

/* SELECT */

-- 1. Mostrar todos los pacientes.
select * from Pacientes;

-- 2. Mostrar todos los médicos.
select * from Medicos;

-- 3. Mostrar todas las especialidades.
select * from Especialidades;

-- 4. Mostrar todas las citas.
select * from Citas;

-- 5. Mostrar pacientes ordenados por apellido.
select id_paciente, nombres, apellido, cedula, correo
from Pacientes
order by apellido asc;

-- 6. Mostrar médicos ordenados por salario.
select id_medico, nombres, apellidos, salario
from Medicos
order by salario desc;

-- 7. Mostrar citas del día actual.
select *
from Citas
where cast(fecha as date) = cast(getdate() as date);

-- 8. Mostrar habitaciones disponibles.
select *
from Habitaciones
where disponibilidad = 1;

-- 9. Mostrar cantidad de pacientes registrados.
select count(*) as total_pacientes
from Pacientes;

-- 10. Mostrar cantidad de citas por médico.
select m.id_medico,

       m.nombres + ' ' + m.apellidos as medico,
       count(c.id_cita) as total_citas
from Medicos m
left join Citas c on c.id_medico = m.id_medico
group by m.id_medico, m.nombres, m.apellidos
order by total_citas desc;

go
