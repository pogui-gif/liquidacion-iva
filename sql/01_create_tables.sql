-- =====================================================
-- PROYECTO: Liquidación IVA
-- ARCHIVO: 01_create_tables.sql
-- OBJETIVO: Crear tablas DIAN y Contabilidad
-- =====================================================

-- ===============================
-- TABLA: facturacion_dian
-- ===============================
DROP TABLE IF EXISTS facturacion_dian;

CREATE TABLE facturacion_dian (
    id                 NUMERIC(10,0),
    tipo_documento     TEXT,              -- FV, NC, ND
    numero_documento   TEXT,
    fecha_emision      DATE,
    nit_emisor         TEXT,
    nit_receptor       TEXT,
    base_gravable      NUMERIC(18,2),
    valor_iva          NUMERIC(18,2),
    valor_total        NUMERIC(18,2),
    tarifa_iva         NUMERIC(5,2),
    estado             TEXT               -- ACEPTADA, ANULADA
);

-- ===============================
-- TABLA: facturacion_contable
-- ===============================
DROP TABLE IF EXISTS facturacion_contable;

CREATE TABLE facturacion_contable (
    id                 SERIAL PRIMARY KEY,
    numero_documento   TEXT,
    fecha_contable     DATE,
    nit_tercero        TEXT,
    cuenta_contable    TEXT,
    base_gravable      NUMERIC(18,2),
    valor_iva          NUMERIC(18,2),
    debito             NUMERIC(18,2),
    credito            NUMERIC(18,2),
    estado             TEXT               -- REGISTRADA, ANULADA
);

-- ===============================
-- ÍNDICES (mejoran conciliación)
-- ===============================
-- CREATE INDEX idx_dian_numero_doc ON facturacion_dian (numero_documento);
-- CREATE INDEX idx_dian_nit_receptor ON facturacion_dian (nit_receptor);

-- CREATE INDEX idx_contable_numero_doc ON facturacion_contable (numero_documento);
-- CREATE INDEX idx_contable_nit ON facturacion_contable (nit_tercero);
