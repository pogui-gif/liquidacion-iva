/*Par este caso donde la importación se complica debido a la fuente, se recomienda crear una tabla con una sola columna e mportar los datos a esta tabla
posteriormente realizaremos la limpieza */

create table alegra_raw(
	raw_line text
);

SELECT raw_line,
       LENGTH(raw_line) - LENGTH(REPLACE(raw_line, ';', '')) AS num_delimitadores
FROM alegra_raw
LIMIT 10;

create table reporte_alegra_v1 as 
select
	split_part(raw_line,';',1) as fecha_emision,
	split_part(raw_line,';',2) as tipo_documento,
	split_part(raw_line,';',3) as numero_documento,
	split_part(raw_line,';',4) as tipo_factura,
	split_part(raw_line,';',5) as estado,
	split_part(raw_line,';',6) as nombre_receptor,
	split_part(raw_line,';',7) as id_receptor,
	split_part(raw_line,';',8) as valor_unitario,
	split_part(raw_line,';',9) as descuento,
	split_part(raw_line,';',10) as iva,
	split_part(raw_line,';',11) as total,
	split_part(raw_line,';',12) as subtotal,
	split_part(raw_line,';',13) as total_factura,
	split_part(raw_line,';',14) as base_retencion,
	split_part(raw_line,';',15) as valor_retencion
from alegra_raw
where raw_line Not like '%ESTADO%';
	
select *
from reporte_alegra_v1
limit 10;

-- Realizaremos la asignación de los atributos de cada columna según corresponda.
alter table reporte_alegra_v1 
alter column fecha_emision type date using to_date(fecha_emision, 'DD-MM-YYYY');

-- crearemos una columna separando día, mes y año
alter table reporte_alegra_v1 
add column dia integer,
add column mes integer,
add column anio integer;

update reporte_alegra_v1 rav 
set
	dia = extract(day from fecha_emision),
	mes = extract(month from fecha_emision),
	anio = extract(year from fecha_emision);

-- agregamos una columna que me indique el nombre del mes según el numero
alter table reporte_alegra_v1 
add column periodo text;


-- hora con un CASE asignaremos el respectivo mes
update reporte_alegra_v1 rav 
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


-- 1. Reemplazar separadores y normalizar decimal
UPDATE reporte_alegra_v1 rav 
SET valor_unitario  = replace(replace(rav.valor_unitario,'.',''),',','.'),
    descuento       = replace(replace(rav.descuento,'.',''),',','.'),
    iva             = replace(replace(rav.iva,'.',''),',','.'),
    total           = replace(replace(rav.total,'.',''),',','.'),
    subtotal        = replace(replace(rav.subtotal,'.',''),',','.'),
    total_factura   = replace(replace(rav.total_factura,'.',''),',','.'),
    base_retencion  = replace(replace(rav.base_retencion,'.',''),',','.'),
    valor_retencion = replace(replace(rav.valor_retencion,'.',''),',','.');

-- 2. Convertir a NUMERIC solo si hay valor, usando NULLIF
UPDATE reporte_alegra_v1 rav
SET valor_unitario  = round(CAST(NULLIF(rav.valor_unitario,'') AS numeric)),
    descuento       = round(CAST(NULLIF(rav.descuento,'') AS numeric)),
    iva             = round(CAST(NULLIF(rav.iva,'') AS numeric)),
    total           = round(CAST(NULLIF(rav.total,'') AS numeric)),
    subtotal        = round(CAST(NULLIF(rav.subtotal,'') AS numeric)),
    total_factura   = round(CAST(NULLIF(rav.total_factura,'') AS numeric)),
    base_retencion  = round(CAST(NULLIF(rav.base_retencion,'') AS numeric)),
    valor_retencion = round(CAST(NULLIF(rav.valor_retencion,'') AS numeric));


select column_name, data_type
from information_schema."columns" c 
where table_name = 'reporte_alegra_v1';

ALTER TABLE reporte_alegra_v1
ALTER COLUMN valor_unitario TYPE numeric USING NULLIF(valor_unitario,'')::numeric,
ALTER COLUMN descuento TYPE numeric USING NULLIF(descuento,'')::numeric,
ALTER COLUMN iva TYPE numeric USING NULLIF(iva,'')::numeric,
ALTER COLUMN total TYPE numeric USING NULLIF(total,'')::numeric,
ALTER COLUMN subtotal TYPE numeric USING NULLIF(subtotal,'')::numeric,
ALTER COLUMN total_factura TYPE numeric USING NULLIF(total_factura,'')::numeric,
ALTER COLUMN base_retencion TYPE numeric USING NULLIF(base_retencion,'')::numeric,
ALTER COLUMN valor_retencion TYPE numeric USING NULLIF(valor_retencion,'')::numeric;