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

