use master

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

--Seleccionar HospitalDB para trabajar
use HospitalDB
go

--Crear la tabla Pacientes
create table Pacientes(
id_paciente int identity(1,1) constraint PK_paciente primary key,
nombres nvarchar(60) not null,
apellido nvarchar(60) not null, 
cedula nvarchar(14) not null constraint U_cedula_paciente unique, 
correo nvarchar(100) not null constraint U_correo_paciente unique, 
fecha_nacimiento date not null constraint CHK_fecha_nacimiento_paciente check(fecha_nacimiento <+ getdate()),
is_active bit constraint DF_is_active_pacientes default 1,
created_at datetime constraint DF_created_at_paciente default getdate(),
updated_at datetime null,
deleted_at datetime null

);


--crear la tabla especialidades 
create table Especialidades(
id_especialidad int identity(1,1) constraint PK_especialidad primary key, 
nombre_especialidad nvarchar(50) not null, 
descripcion nvarchar(max) null,
created_at datetime constraint DF_created_at_especialidad default getdate(),
updated_at datetime null,
deleted_at datetime null
);

--Crear la tabla de Medicos 
create table Medicos(
id_medico int identity(1,1) constraint Pk_medicos primary key,
nombres nvarchar(60) not null,
apellidos nvarchar(60) not null, 
cedula nvarchar(14) not null constraint U_cedula_medico unique, 
correo nvarchar(100) not null constraint U_correo_medico unique,
id_especialidad int constraint FK_especialidad_medico foreign key (id_especialidad) references Especialidades(id_especialidad), 
salario decimal(10,2) not null constraint CHK_salario_medico check(salario > 0),
fecha_nacimiento date not null constraint CHK_fecha_nacimiento_medico check(fecha_nacimiento <=  getdate()), 
created_at datetime constraint DF_created_at_medico default getdate(),
updated_at datetime null,
deleted_at datetime null
);



-- crear la tabla citas
create table Citas(
id_cita int identity(1,1) constraint PK_cita primary key, 
fecha datetime not null, 
id_paciente int constraint FK_paciente_cita foreign key (id_paciente) references Pacientes(id_paciente),
id_medico int constraint FK_medico_cita foreign key(id_medico) references Medicos(id_medico),
created_at datetime constraint DF_created_at_cita default getdate(),
updated_at datetime null,
deleted_at datetime null
);

-- crear la tabla habitaciones 
create table Habitaciones(
id_habitacion int identity(1,1) constraint pk_habitacion primary key, 
numero_habitacion nvarchar(5) not null constraint U_numero_habitacion unique, 
id_paciente int constraint FK_paciente_habitacion foreign key (id_paciente) references Pacientes(id_paciente),
created_at datetime constraint DF_created_at_habitaciones default getdate(),
updated_at datetime null,
deleted_at datetime null
);

-- crear la tabla tratamientos 
create table Tratamientos(
id_tratamiento int identity(1,1) constraint PK_tratamiento primary key, 
id_paciente int constraint FK_paciente_tratamientos foreign key (id_paciente) references Pacientes(id_paciente),
descripcion nvarchar(max) not null,
created_at datetime not null constraint DF_created_at_tratamiento default getdate(),
updated_at datetime null,
deleted_at datetime null

);

-- crear la tabla medicamento
create table Medicamentos(
id_medicamento int identity(1,1) constraint PK_medicamento primary key, 
nombre_medicamento nvarchar(50) not null, 
id_tratamiento int constraint FK_tratamientos_medicamentos foreign key (id_tratamiento) references Tratamientos(id_tratamiento),
stock int constraint DF_stock_medicamento default 0, 
created_at datetime constraint DF_created_at_medicamento default getdate(),
updated_at datetime null,
deleted_at datetime null

);


/* ALTERS */

-- Agregar columna teléfono a Pacientes.
Alter table pacientes
Add telefono nvarchar(15) null;



-- Agregar columna dirección a Pacientes.
Alter table pacientes
Add direccion nvarchar(150) null;



-- Agregar columna género.
Alter table pacientes
Add genero nvarchar(20) null;



-- Agregar columna tipo_sangre.
Alter table pacientes
Add tipo_sangre nvarchar(5) null;



-- Agregar columna fecha_nacimiento.
Alter table pacientes
Add fecha_nacimiento date null;



-- Modificar tamaño del campo nombre.
Alter table pacientes
Alter column nombres nvarchar(100) not null;



-- Modificar tamaño del campo dirección.
Alter table pacientes
Alter column direccion nvarchar(200) null;



-- Agregar columna experiencia a Médicos.
Alter table medicos
Add experiencia int null;



-- Agregar columna turno.
Alter table medicos
Add turno nvarchar(30) null;



-- Agregar columna observaciones.
Alter table medicos
Add observaciones nvarchar(max) null;



-- Eliminar columna observaciones.
Alter table medicos
Drop column observaciones;



-- Agregar columna estado a Citas.
Alter table citas
Add estado nvarchar(30) null;



-- Agregar columna costo_consulta.
Alter table citas
Add costo_consulta decimal(10,2) null;



-- Modificar tipo de dato del costo.
Alter table citas
Alter column costo_consulta decimal(12,2) null;



-- Agregar columna disponibilidad a Habitaciones.
Alter table habitaciones
Add disponibilidad bit null;

/* DROP */

-- 1. Eliminar una tabla temporal.
create table TempPrueba (id int, nombre nvarchar(50));
drop table TempPrueba;

-- 2. Eliminar una restricción CHECK.
alter table Pacientes
drop constraint CHK_fecha_nacimiento_paciente;

-- 3. Eliminar una restricción UNIQUE.
alter table Pacientes
drop constraint U_cedula_paciente;
-- La volvemos a agregar para no romper la integridad
alter table Pacientes
add constraint U_cedula_paciente unique (cedula);

-- 4. Eliminar una columna.
alter table Medicos
drop column turno;

-- 5. Eliminar una tabla de pruebas.
create table TablaPrueba (id int, descripcion nvarchar(100));
drop table TablaPrueba;

-- 6. Crear y eliminar una tabla Auditoria.
create table Auditoria (
    id_auditoria int identity(1,1) primary key,
    accion       nvarchar(50),
    fecha        datetime default getdate()
);
drop table Auditoria;

-- 7. Crear y eliminar una tabla Logs.
create table Logs (
    id_log   int identity(1,1) primary key,
    mensaje  nvarchar(max),
    fecha    datetime default getdate()
);
drop table Logs;

-- 8. Eliminar una FOREIGN KEY.
alter table Medicamentos
drop constraint FK_tratamientos_medicamentos;
-- La volvemos a agregar para mantener integridad
alter table Medicamentos
add constraint FK_tratamientos_medicamentos
    foreign key (id_tratamiento) references Tratamientos(id_tratamiento);

-- 9. Eliminar una tabla MedicamentosPrueba.
create table MedicamentosPrueba (id int, nombre nvarchar(50));
drop table MedicamentosPrueba;

-- 10. Eliminar una base de datos de pruebas.
create database HospitalDBPrueba;
go
alter database HospitalDBPrueba set single_user with rollback immediate;
drop database HospitalDBPrueba;
go
use HospitalDB;
go


/* INSERT */

-- 1. Insertar 5 especialidades médicas.
insert into Especialidades (nombre_especialidad, descripcion) values
('Cardiología',     'Especialidad enfocada en el corazón y sistema circulatorio'),
('Neurología',      'Especialidad del sistema nervioso central y periférico'),
('Pediatría',       'Atención médica a niños y adolescentes'),
('Dermatología',    'Diagnóstico y tratamiento de enfermedades de la piel'),
('Traumatología',   'Tratamiento de lesiones del sistema musculoesquelético');

-- 2. Insertar 10 médicos.
insert into Medicos (nombres, apellidos, cedula, correo, id_especialidad, salario, fecha_nacimiento, experiencia) values
('Carlos',    'Martínez',   '001-010180-0001K', 'carlos.martinez@hospital.com',  1, 45000.00, '1980-01-01', 15),
('Ana',       'López',      '001-150285-0002F', 'ana.lopez@hospital.com',         2, 47000.00, '1985-02-15', 10),
('Roberto',   'García',     '001-200390-0003G', 'roberto.garcia@hospital.com',    3, 40000.00, '1990-03-20', 5),
('María',     'Hernández',  '001-050175-0004H', 'maria.hernandez@hospital.com',   4, 43000.00, '1975-01-05', 20),
('José',      'Pérez',      '001-120488-0005J', 'jose.perez@hospital.com',        5, 42000.00, '1988-04-12', 8),
('Laura',     'Rodríguez',  '001-300692-0006L', 'laura.rodriguez@hospital.com',   1, 46000.00, '1992-06-30', 7),
('Miguel',    'Sánchez',    '001-180577-0007M', 'miguel.sanchez@hospital.com',    2, 48000.00, '1977-05-18', 18),
('Patricia',  'Ramírez',    '001-250983-0008P', 'patricia.ramirez@hospital.com',  3, 41000.00, '1983-09-25', 12),
('Fernando',  'Torres',     '001-080186-0009F', 'fernando.torres@hospital.com',   4, 44000.00, '1986-01-08', 9),
('Gabriela',  'Flores',     '001-140291-0010G', 'gabriela.flores@hospital.com',   5, 43500.00, '1991-02-14', 6);

-- 3. Insertar 20 pacientes.
insert into Pacientes (nombres, apellido, cedula, correo, fecha_nacimiento, telefono, direccion, genero, tipo_sangre) values
('Juan',       'Ruiz',        '001-010190-1001A', 'juan.ruiz@mail.com',        '1990-01-01', '88001001', 'Managua',     'Masculino',  'O+'),
('Sofía',      'Mendez',      '001-020291-1002B', 'sofia.mendez@mail.com',     '1991-02-02', '88001002', 'León',        'Femenino',   'A+'),
('Diego',      'Castro',      '001-030392-1003C', 'diego.castro@mail.com',     '1992-03-03', '88001003', 'Granada',     'Masculino',  'B+'),
('Valeria',    'Jiménez',     '001-040493-1004D', 'valeria.jimenez@mail.com',  '1993-04-04', '88001004', 'Masaya',      'Femenino',   'AB+'),
('Andrés',     'Morales',     '001-050594-1005E', 'andres.morales@mail.com',   '1994-05-05', '88001005', 'Estelí',      'Masculino',  'O-'),
('Camila',     'Ortega',      '001-060695-1006F', 'camila.ortega@mail.com',    '1995-06-06', '88001006', 'Chinandega',  'Femenino',   'A-'),
('Luis',       'Vargas',      '001-070796-1007G', 'luis.vargas@mail.com',      '1996-07-07', '88001007', 'Matagalpa',   'Masculino',  'B-'),
('Isabella',   'Ríos',        '001-080897-1008H', 'isabella.rios@mail.com',    '1997-08-08', '88001008', 'Jinotepe',    'Femenino',   'AB-'),
('Sebastián',  'Reyes',       '001-090998-1009I', 'sebastian.reyes@mail.com',  '1998-09-09', '88001009', 'Rivas',       'Masculino',  'O+'),
('Natalia',    'Cruz',        '001-101099-1010J', 'natalia.cruz@mail.com',     '1999-10-10', '88001010', 'Bluefields',  'Femenino',   'A+'),
('Mateo',      'Guerrero',    '001-111100-1011K', 'mateo.guerrero@mail.com',   '2000-11-11', '88001011', 'Ocotal',      'Masculino',  'B+'),
('Valentina',  'Aguilar',     '001-120201-1012L', 'valentina.aguilar@mail.com','2001-12-02', '88001012', 'Somoto',      'Femenino',   'O+'),
('Emilio',     'Navarro',     '001-130302-1013M', 'emilio.navarro@mail.com',   '2002-03-13', '88001013', 'Boaco',       'Masculino',  'A+'),
('Renata',     'Vega',        '001-140403-1014N', 'renata.vega@mail.com',      '2003-04-14', '88001014', 'Juigalpa',    'Femenino',   'B+'),
('Santiago',   'Medina',      '001-150504-1015O', 'santiago.medina@mail.com',  '2004-05-15', '88001015', 'Managua',     'Masculino',  'AB+'),
('Lucía',      'Cabrera',     '001-160605-1016P', 'lucia.cabrera@mail.com',    '2005-06-16', '88001016', 'León',        'Femenino',   'O-'),
('Tomás',      'Fuentes',     '001-170706-1017Q', 'tomas.fuentes@mail.com',    '2006-07-17', '88001017', 'Granada',     'Masculino',  'A-'),
('Daniela',    'Ibarra',      '001-180807-1018R', 'daniela.ibarra@mail.com',   '2007-08-18', '88001018', 'Masaya',      'Femenino',   'B-'),
('Nicolás',    'Palacios',    '001-190908-1019S', 'nicolas.palacios@mail.com', '2008-09-19', '88001019', 'Estelí',      'Masculino',  'AB-'),
('Mariana',    'Espinoza',    '001-201009-1020T', 'mariana.espinoza@mail.com', '2009-10-20', '88001020', 'Chinandega',  'Femenino',   'O+');

-- 4. Insertar 15 citas.
insert into Citas (fecha, id_paciente, id_medico, estado, costo_consulta) values
('2025-06-01 08:00', 1,  1, 'Completada',  500.00),
('2025-06-02 09:00', 2,  2, 'Completada',  600.00),
('2025-06-03 10:00', 3,  3, 'Cancelada',   400.00),
('2025-06-04 11:00', 4,  4, 'Completada',  550.00),
('2025-06-05 08:30', 5,  5, 'Pendiente',   480.00),
('2025-06-06 09:30', 6,  6, 'Completada',  520.00),
('2025-06-07 10:30', 7,  7, 'Cancelada',   600.00),
('2025-06-08 11:30', 8,  8, 'Completada',  470.00),
('2025-06-09 08:00', 9,  9, 'Pendiente',   510.00),
('2025-06-10 09:00', 10, 10,'Completada',  530.00),
('2025-06-11 10:00', 11,  1,'Pendiente',   500.00),
('2025-06-12 11:00', 12,  2,'Completada',  600.00),
('2025-06-13 08:30', 13,  3,'Cancelada',   400.00),
('2025-06-14 09:30', 14,  4,'Completada',  550.00),
('2025-06-15 10:30', 15,  5,'Pendiente',   480.00);

-- 5. Insertar 10 habitaciones.
insert into Habitaciones (numero_habitacion, id_paciente, disponibilidad) values
('H001', 1,  0),
('H002', 2,  0),
('H003', 3,  0),
('H004', 4,  0),
('H005', 5,  0),
('H006', NULL, 1),
('H007', NULL, 1),
('H008', NULL, 1),
('H009', NULL, 1),
('H010', NULL, 1);

-- 6. Insertar 10 tratamientos.
insert into Tratamientos (id_paciente, descripcion) values
(1,  'Tratamiento cardiovascular con medicación antihipertensiva'),
(2,  'Terapia neurológica con seguimiento mensual'),
(3,  'Control pediátrico y vacunación'),
(4,  'Tratamiento dermatológico con cremas y antibióticos'),
(5,  'Rehabilitación física por fractura de tobillo'),
(6,  'Tratamiento de arritmia con betabloqueadores'),
(7,  'Control de migraña crónica'),
(8,  'Seguimiento posoperatorio pediátrico'),
(9,  'Tratamiento de psoriasis moderada'),
(10, 'Fisioterapia por lesión de rodilla');

-- 7. Insertar 20 medicamentos.
insert into Medicamentos (nombre_medicamento, id_tratamiento, stock) values
('Enalapril 10mg',       1,  50),
('Aspirina 100mg',       1,  80),
('Carbamazepina 200mg',  2,  40),
('Vitamina D3',          3,  100),
('Clotrimazol crema',    4,  60),
('Ibuprofeno 400mg',     5,  70),
('Calcio 500mg',         5,  90),
('Propranolol 40mg',     6,  55),
('Sumatriptán 50mg',     7,  30),
('Paracetamol 500mg',    8,  120),
('Betametasona crema',   9,  45),
('Diclofenaco 50mg',     10, 65),
('Omeprazol 20mg',       1,  85),
('Metformina 500mg',     2,  75),
('Amoxicilina 500mg',    4,  95),
('Loratadina 10mg',      9,  110),
('Metoclopramida 10mg',  7,  35),
('Prednisona 5mg',       6,  50),
('Ciprofloxacino 500mg', 3,  60),
('Ranitidina 150mg',     10, 40);

-- 8. Insertar pacientes con todos los campos.
insert into Pacientes (nombres, apellido, cedula, correo, fecha_nacimiento, telefono, direccion, genero, tipo_sangre) values
('Roberto', 'Alvarado', '001-010185-2001A', 'roberto.alvarado@mail.com', '1985-01-01', '89990001', 'Av. Central 100, Managua', 'Masculino', 'O+'),
('Carmen',  'Bonilla',  '001-020286-2002B', 'carmen.bonilla@mail.com',   '1986-02-02', '89990002', 'Calle Norte 200, León',   'Femenino',  'A+');

-- 9. Insertar médicos especialistas.
insert into Medicos (nombres, apellidos, cedula, correo, id_especialidad, salario, fecha_nacimiento, experiencia) values
('Alejandro', 'Castillo',  '001-010170-9001A', 'alejandro.castillo@hospital.com', 1, 55000.00, '1970-01-01', 25),
('Beatriz',   'Delgado',   '001-020275-9002B', 'beatriz.delgado@hospital.com',    2, 57000.00, '1975-02-02', 22);

-- 10. Insertar citas con fecha actual.
insert into Citas (fecha, id_paciente, id_medico, estado, costo_consulta) values
(getdate(), 1, 1, 'Pendiente', 500.00),
(getdate(), 2, 2, 'Pendiente', 600.00);

-- 11. Insertar citas futuras.
insert into Citas (fecha, id_paciente, id_medico, estado, costo_consulta) values
(dateadd(day, 7,  getdate()), 3, 3, 'Pendiente', 400.00),
(dateadd(day, 14, getdate()), 4, 4, 'Pendiente', 550.00);

-- 12. Insertar habitaciones ocupadas.
insert into Habitaciones (numero_habitacion, id_paciente, disponibilidad) values
('H011', 11, 0),
('H012', 12, 0);

-- 13. Insertar habitaciones disponibles.
insert into Habitaciones (numero_habitacion, id_paciente, disponibilidad) values
('H013', NULL, 1),
('H014', NULL, 1);

-- 14. Insertar tratamientos activos.
insert into Tratamientos (id_paciente, descripcion) values
(11, 'Control de hipertensión arterial en curso'),
(12, 'Seguimiento neurológico activo');

-- 15. Insertar tratamientos finalizados.
insert into Tratamientos (id_paciente, descripcion) values
(13, 'Tratamiento de acné completado'),
(14, 'Rehabilitación de hombro finalizada');


/* UPDATE */

-- 1. Actualizar teléfono de un paciente.
update Pacientes
set telefono  = '87654321',
    updated_at = getdate()
where id_paciente = 1;

-- 2. Actualizar dirección de un paciente.
update Pacientes
set direccion  = 'Colonia Centro América, Managua',
    updated_at = getdate()
where id_paciente = 2;

-- 3. Actualizar salario de un médico.
update Medicos
set salario    = 50000.00,
    updated_at = getdate()
where id_medico = 1;

-- 4. Actualizar turno de un médico.
-- (La columna turno fue eliminada en el Módulo IV; la recreamos primero)
alter table Medicos add turno nvarchar(30) null;

update Medicos
set turno      = 'Nocturno',
    updated_at = getdate()
where id_medico = 2;

-- 5. Cambiar estado de una cita.
update Citas
set estado     = 'Cancelada',
    updated_at = getdate()
where id_cita = 3;

-- 6. Actualizar costo de consulta.
update Citas
set costo_consulta = 750.00,
    updated_at     = getdate()
where id_cita = 1;

-- 7. Actualizar nombre de especialidad.
update Especialidades
set nombre_especialidad = 'Cardiología Clínica',
    updated_at          = getdate()
where id_especialidad = 1;

-- 8. Actualizar disponibilidad de habitación.
update Habitaciones
set disponibilidad = 1,
    id_paciente    = NULL,
    updated_at     = getdate()
where id_habitacion = 1;

-- 9. Actualizar tratamiento activo.
update Tratamientos
set descripcion = 'Tratamiento cardiovascular con medicación ajustada',
    updated_at  = getdate()
where id_tratamiento = 1;

-- 10. Actualizar medicamento.
update Medicamentos
set stock      = 100,
    updated_at = getdate()
where id_medicamento = 1;

-- 11. Actualizar correo de paciente.
update Pacientes
set correo     = 'juan.ruiz.nuevo@mail.com',
    updated_at = getdate()
where id_paciente = 1;

-- 12. Actualizar correo de médico.
update Medicos
set correo     = 'carlos.martinez.nuevo@hospital.com',
    updated_at = getdate()
where id_medico = 1;

-- 13. Actualizar fecha de cita.
update Citas
set fecha      = dateadd(day, 3, getdate()),
    updated_at = getdate()
where id_cita = 2;

-- 14. Actualizar experiencia del médico.
update Medicos
set experiencia = 16,
    updated_at  = getdate()
where id_medico = 1;

-- 15. Actualizar tipo de sangre.
update Pacientes
set tipo_sangre = 'AB+',
    updated_at  = getdate()
where id_paciente = 3;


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

-- 7. Eliminar pacientes sin citas.
delete from Pacientes
where id_paciente not in (select distinct id_paciente from Citas where id_paciente is not null);

-- 8. Eliminar habitaciones vacías (disponibles y sin paciente).
delete from Habitaciones
where disponibilidad = 1
  and id_paciente is null;

-- 9. Eliminar medicamentos sin stock.
delete from Medicamentos
where stock = 0;

-- 10. Eliminar registros de prueba (médicos insertados como prueba en módulo V, punto 9).
delete from Medicos
where cedula in ('001-010170-9001A', '001-020275-9002B');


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

-- 6. Mostrar médicos ordenados por salario descendente.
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
       count(c.id_cita)              as total_citas
from Medicos m
left join Citas c on c.id_medico = m.id_medico
group by m.id_medico, m.nombres, m.apellidos
order by total_citas desc;