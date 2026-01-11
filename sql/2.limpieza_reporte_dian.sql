-- Al importar la tabla de origen, se importaron los datos en una sola columna dividida por ; dividiremos las columnas y sus respectivos datos


--1. reemplezamos el nombre de la columna inicial, recortandolo para manejar los siguientes scripts
alter table reporte_dian_v1
rename column "Tipo de documento;CUFE/CUDE;Folio;Prefijo;Divisa;Forma de Pago;Medio de Pago;Fecha Emisión;Fecha Recepción;NIT Emisor;Nombre Emisor;NIT Receptor;Nombre Receptor;IVA;ICA;IC;INC;Timbre;INC Bolsas;IN Carbono;IN Combustibles;IC Datos;ICL;INPP;IBUA;ICUI;Rete IVA;Rete Renta;Rete ICA;Total;Estado;Grupo" to raw_line;

--verificamos la estructura de la tabla.
select column_name, data_type
from information_schema.columns
where table_name = 'reporte_dian_v1';

/*crearemos una tabla con los datos estructurados y separados en base de la tabla original, el comando where nos sirve para eliminar durante la creacion
la fila de encabezados.
create table reporte_dian_clean as
select
	split_part(raw_line,';',1) as tipo_documento,
	split_part(raw_line,';',2) as cufe,
	split_part(raw_line,';',3) as folio,
	split_part(raw_line,';',4) as prefijo,
	split_part(raw_line,';',5) as divisa,
	split_part(raw_line,';',6) as forma_pago,
	split_part(raw_line,';',7) as medio_pago,
	split_part(raw_line,';',8) as fecha_emision,
	split_part(raw_line,';',9) as fecha_recepcion,
	split_part(raw_line,';',10) as id_emisor,
	split_part(raw_line,';',11) as nombre_emisor,
	split_part(raw_line,';',12) as id_receptor,
	split_part(raw_line,';',13) as nombre_receptor,
	split_part(raw_line,';',14) as iva,
	split_part(raw_line,';',15) as ica,
	split_part(raw_line,';',16) as ic,
	split_part(raw_line,';',17) as inc,
	split_part(raw_line,';',18) as timbre,
	split_part(raw_line,';',19) as inc_bolsas,
	split_part(raw_line,';',20) as in_carbono,
	split_part(raw_line,';',21) as in_combustibles,
	split_part(raw_line,';',22) as ic_datos,
	split_part(raw_line,';',23) as icl,
	split_part(raw_line,';',24) as inpp,
	split_part(raw_line,';',25) as ibua,
	split_part(raw_line,';',26) as icui,
	split_part(raw_line,';',27) as rete_iva,
	split_part(raw_line,';',28) as rete_renta,
	split_part(raw_line,';',29) as rete_ica,
	split_part(raw_line,';',30) as total,
	split_part(raw_line,';',31) as estado,
	split_part(raw_line,';',32) as grupo
from reporte_dian_v1
where raw_line not like '%nit%';*/

--validamos que se haya creado y separado correctamente la tabla

select *
from reporte_dian_v1 rd
limit 20;

-- iniciaremos a limpioar y estructurar los datos, eliminando columnas innecesarias para este analisis, agrupando las que se requieran y creando nuevas columnas.
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
---1. LA PRIMERA ETAPA SERA LA CREACIÓN DE LAS NUEVAS COLUMNAS

--- Crearemos la columna numero documento, uniendo las columnas prefijo y folio lo que nos dará el numero documento, este será nuestro pk
alter table reporte_dian_v1
add column numero_documento varchar(50);

--- Uniremos el prefijo y folio, usaremos trim para evitar espacios
update reporte_dian_v1
set numero_documento =
	case 
		when "Prefijo" is null or "Prefijo"  = ''
			then trim("Folio" )
		else trim("Prefijo" ) || trim("Folio" )
	end;

--- Validamos que no se hayan creado registros únicos o nulos ya que esta será nuestra pk
select rdv.numero_documento, count(*)
from reporte_dian_v1 rdv
group by rdv.numero_documento
having count(*) > 1
	or rdv.numero_documento is null

--- Asignaremos la pk a la columna numero_documento
alter table reporte_dian_v1
add constraint pk_reporte_dian_v1
primary key(numero_documento);

--- Verificamos la estructura de la tabla
select column_name, data_type, c.character_maximum_length, c.is_nullable 
from information_schema."columns" c
where table_name = 'reporte_dian_v1';

--- Con este código verificamos cuales son nuestras llaves prmarias y las restricciones de cada columna
select
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
  ON tc.constraint_name = kcu.constraint_name
WHERE tc.table_name = 'reporte_dian_v1';

----------------------------------------------------------------------------------------------------------------
--2. AJUSTAREMOS LOS ATRIBUTOS DE LAS COLUMNAS QUE CORRESPONDAN CON SU RESPECTIVO DATO	
--- Para las columnas con valores númericos, elimninaremos separadores de mil y normalizaremos los decimales
update reporte_dian_v1 rdv 
set iva   = replace(replace(iva,'.',''),',','.'),
	total = replace(replace(total,'.',''),',','.');
where
	iva is not null
	and iva not in ('ZZZ', '')
	and total is not null
	and total not in ('ZZZ','');

--- ahora convertimos a tipo numérico, para este caso usaremos numeric para precisión fiscal
update reporte_dian_v1 rdv
set
iva = round(cast(iva as numeric)),
total = round(cast(total as numeric));




-- Este código me permite crear un script sql que me genera el código para ajustar los nombres de las columnas sin necesidad de redaxctar uno a uno
select 
    'ALTER TABLE reporte_dian_v1 RENAME COLUMN "' 
    || column_name 
    || '" TO ' 
    || LOWER(REPLACE(column_name, ' ', '_')) 
    || ';' AS sql_rename
FROM information_schema.columns
WHERE table_name = 'reporte_dian_v1';

ALTER TABLE reporte_dian_v1 RENAME COLUMN "Tipo de documento" TO tipo_de_documento;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "CUFE/CUDE" TO cufe;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Folio" TO folio;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Prefijo" TO prefijo;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Divisa" TO divisa;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Forma de Pago" TO forma_de_pago;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Medio de Pago" TO medio_de_pago;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "fecha_emisión" TO fecha_emision;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Fecha Recepción" TO fecha_recepcion;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "NIT Emisor" TO nit_emisor;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Nombre Emisor" TO nombre_emisor;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "NIT Receptor" TO nit_receptor;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Nombre Receptor" TO nombre_receptor;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "IVA" TO iva;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "ICA" TO ica;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "IC" TO ic;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "INC" TO inc;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Timbre" TO timbre;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "INC Bolsas" TO inc_bolsas;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "IN Carbono" TO in_carbono;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "IN Combustibles" TO in_combustibles;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "IC Datos" TO ic_datos;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "ICL" TO icl;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "INPP" TO inpp;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "IBUA" TO ibua;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "ICUI" TO icui;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Rete IVA" TO rete_iva;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Rete Renta" TO rete_renta;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Rete ICA" TO rete_ica;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Total" TO total;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Estado" TO estado;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "Grupo" TO grupo;
ALTER TABLE reporte_dian_v1 RENAME COLUMN "numero_documento" TO numero_documento;

-- Ahora ajustaremos los tipos de columnas (numericas y de fecha, eliminaremos columnas que no necesitamos y agregaremos las que se requieran)
-- cambiamos el tipo de columnas
alter table reporte_dian_v1 
alter column iva type numeric using iva::numeric;

alter table reporte_dian_v1 
alter column total type numeric using total::numeric;

alter table reporte_dian_v1 
alter column fecha_emision type date using to_date(fecha_emision, 'DD-MM-YYYY');

-- eliminamos las columnas que no necesitamos
alter table reporte_dian_v1
drop column medio_de_pago,
drop column ica,
drop column ic,
drop column inc,
drop column timbre,
drop column inc_bolsas,
drop column in_carbono,
drop column in_combustibles,
drop column ic_datos,
drop column icl,
drop column inpp,
drop column ibua,
drop column icui;

-- crearemos columnas derivadas de la fecha de emisión y las alimentamos de la columna fecha emision

alter table reporte_dian_v1 
add column dia integer,
add column mes integer,
add column anio integer;

update reporte_dian_v1 rdv 
set
	dia = extract(day from fecha_emision),
	mes = extract(month from fecha_emision),
	anio = extract(year from fecha_emision);

-- agregamos una columna que me indique el nombre del mes según el numero
alter table reporte_dian_v1 
add column perido text;

alter table reporte_dian_v1 
rename perido to periodo;

-- ahora con un CASE asignaremos el respectivo mes
update reporte_dian_v1 rdv 
set periodo = case mes
	when 1 then 'ene'
	when 2 then 'feb'
	when 3 then 'mar'
	when 4 then 'abr'
	when 5 then 'may'
	when 6 then 'jun'
	when 7 then 'jul'
	when 8 then 'ago'
	when 9 then 'sep'
	when 10 then 'oct'
	when 11 then 'nov'
	when 12 then 'dic'
end;

-- ahora crearemos la columna subtotal restabto los valores del iva al total
alter table reporte_dian_v1 
add column subtotal numeric;

update reporte_dian_v1 rdv 
set subtotal = total - iva;
	

select total, iva, subtotal
from reporte_dian_v1 rdv 
limit 20;


select mes, periodo
from reporte_dian_v1 rdv 
limit 20;

create table reporte_dian_v2 as
select
	numero_documento,	
    tipo_de_documento,
	estado,
	grupo,
	nit_emisor,
	nombre_emisor,
	nit_receptor,
	nombre_receptor,
	periodo,
	fecha_emision,
	dia,
	mes,
	anio,
	subtotal,
	iva,
	rete_iva,
	rete_renta,
	rete_ica,
	total
from reporte_dian_v1;
