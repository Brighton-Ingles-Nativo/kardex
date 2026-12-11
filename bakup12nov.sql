--
-- PostgreSQL database dump
--

\restrict QEgd2eP3STujjKT1dCbrBU0iULkjh2lhc4u1cv9Lavm3HPcgvL6OhxjI3ivVYQb

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-12-10 18:31:00

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 236 (class 1259 OID 17365)
-- Name: areas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.areas (
    id integer NOT NULL,
    nombre text NOT NULL
);


ALTER TABLE public.areas OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 17364)
-- Name: areas_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.areas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.areas_id_seq OWNER TO postgres;

--
-- TOC entry 5250 (class 0 OID 0)
-- Dependencies: 235
-- Name: areas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.areas_id_seq OWNED BY public.areas.id;


--
-- TOC entry 240 (class 1259 OID 17391)
-- Name: centros_costo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.centros_costo (
    id integer NOT NULL,
    codigo text NOT NULL,
    nombre text NOT NULL,
    descripcion text,
    activo boolean DEFAULT true
);


ALTER TABLE public.centros_costo OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 17390)
-- Name: centros_costo_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.centros_costo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.centros_costo_id_seq OWNER TO postgres;

--
-- TOC entry 5251 (class 0 OID 0)
-- Dependencies: 239
-- Name: centros_costo_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.centros_costo_id_seq OWNED BY public.centros_costo.id;


--
-- TOC entry 234 (class 1259 OID 17337)
-- Name: kardex; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.kardex (
    id integer NOT NULL,
    producto_id integer,
    movimiento_detalle_id integer,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    tipo_operacion text NOT NULL,
    cantidad real NOT NULL,
    costo_unitario real NOT NULL,
    costo_total real NOT NULL,
    saldo_cantidad real NOT NULL,
    saldo_costo_unitario real NOT NULL,
    saldo_costo_total real NOT NULL
);


ALTER TABLE public.kardex OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 17336)
-- Name: kardex_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.kardex_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.kardex_id_seq OWNER TO postgres;

--
-- TOC entry 5252 (class 0 OID 0)
-- Dependencies: 233
-- Name: kardex_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.kardex_id_seq OWNED BY public.kardex.id;


--
-- TOC entry 230 (class 1259 OID 17292)
-- Name: movimientos_cabecera; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.movimientos_cabecera (
    id integer NOT NULL,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    tipo_operacion text NOT NULL,
    tipo_comprobante text,
    numero_comprobante text,
    observaciones text,
    tercero_id integer,
    estado text DEFAULT 'CONFIRMADO'::text,
    moneda text DEFAULT 'PEN'::text,
    tipo_cambio real DEFAULT 1.0,
    serie_comprobante text,
    codigo_operacion_sunat text DEFAULT '02'::text,
    area_id integer,
    proyecto_id integer,
    centro_costo_id integer,
    documento_pdf text,
    usuario_id integer
);


ALTER TABLE public.movimientos_cabecera OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 17291)
-- Name: movimientos_cabecera_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.movimientos_cabecera_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.movimientos_cabecera_id_seq OWNER TO postgres;

--
-- TOC entry 5253 (class 0 OID 0)
-- Dependencies: 229
-- Name: movimientos_cabecera_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.movimientos_cabecera_id_seq OWNED BY public.movimientos_cabecera.id;


--
-- TOC entry 232 (class 1259 OID 17313)
-- Name: movimientos_detalle; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.movimientos_detalle (
    id integer NOT NULL,
    cabecera_id integer,
    producto_id integer,
    cantidad real NOT NULL,
    precio_unitario real DEFAULT 0,
    porcentaje_descuento real DEFAULT 0,
    porcentaje_impuesto real DEFAULT 0,
    costo_unitario real NOT NULL,
    costo_total real NOT NULL
);


ALTER TABLE public.movimientos_detalle OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 17312)
-- Name: movimientos_detalle_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.movimientos_detalle_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.movimientos_detalle_id_seq OWNER TO postgres;

--
-- TOC entry 5254 (class 0 OID 0)
-- Dependencies: 231
-- Name: movimientos_detalle_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.movimientos_detalle_id_seq OWNED BY public.movimientos_detalle.id;


--
-- TOC entry 246 (class 1259 OID 17528)
-- Name: permisos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permisos (
    id integer NOT NULL,
    modulo text NOT NULL,
    accion text NOT NULL,
    descripcion text
);


ALTER TABLE public.permisos OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 17527)
-- Name: permisos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.permisos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.permisos_id_seq OWNER TO postgres;

--
-- TOC entry 5255 (class 0 OID 0)
-- Dependencies: 245
-- Name: permisos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.permisos_id_seq OWNED BY public.permisos.id;


--
-- TOC entry 224 (class 1259 OID 17243)
-- Name: productos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.productos (
    id integer NOT NULL,
    codigo text NOT NULL,
    nombre text NOT NULL,
    unidad_medida text NOT NULL,
    tipo_mercaderia text NOT NULL,
    stock_actual real DEFAULT 0,
    costo_promedio real DEFAULT 0,
    stock_minimo real DEFAULT 0,
    codigo_existencia_sunat text DEFAULT '01'::text
);


ALTER TABLE public.productos OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 17242)
-- Name: productos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.productos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.productos_id_seq OWNER TO postgres;

--
-- TOC entry 5256 (class 0 OID 0)
-- Dependencies: 223
-- Name: productos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.productos_id_seq OWNED BY public.productos.id;


--
-- TOC entry 238 (class 1259 OID 17378)
-- Name: proyectos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.proyectos (
    id integer NOT NULL,
    nombre text NOT NULL
);


ALTER TABLE public.proyectos OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 17377)
-- Name: proyectos_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.proyectos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.proyectos_id_seq OWNER TO postgres;

--
-- TOC entry 5257 (class 0 OID 0)
-- Dependencies: 237
-- Name: proyectos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.proyectos_id_seq OWNED BY public.proyectos.id;


--
-- TOC entry 250 (class 1259 OID 17576)
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.refresh_tokens (
    id integer NOT NULL,
    usuario_id integer,
    token text NOT NULL,
    expira_en timestamp without time zone NOT NULL,
    creado_en timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.refresh_tokens OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 17575)
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.refresh_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.refresh_tokens_id_seq OWNER TO postgres;

--
-- TOC entry 5258 (class 0 OID 0)
-- Dependencies: 249
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.refresh_tokens_id_seq OWNED BY public.refresh_tokens.id;


--
-- TOC entry 247 (class 1259 OID 17541)
-- Name: rol_permisos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.rol_permisos (
    rol_id integer NOT NULL,
    permiso_id integer NOT NULL
);


ALTER TABLE public.rol_permisos OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 17514)
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    nombre text NOT NULL,
    descripcion text,
    es_sistema boolean DEFAULT false
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 17513)
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- TOC entry 5259 (class 0 OID 0)
-- Dependencies: 243
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- TOC entry 228 (class 1259 OID 17276)
-- Name: terceros; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.terceros (
    id integer NOT NULL,
    tipo_tercero text NOT NULL,
    documento_identidad text NOT NULL,
    razon_social text NOT NULL,
    direccion text,
    telefono text,
    email text,
    tipo_documento_sunat text DEFAULT '6'::text
);


ALTER TABLE public.terceros OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 17275)
-- Name: terceros_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.terceros_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.terceros_id_seq OWNER TO postgres;

--
-- TOC entry 5260 (class 0 OID 0)
-- Dependencies: 227
-- Name: terceros_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.terceros_id_seq OWNED BY public.terceros.id;


--
-- TOC entry 252 (class 1259 OID 17596)
-- Name: tipos_comprobante; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tipos_comprobante (
    id integer NOT NULL,
    codigo_sunat text,
    nombre text NOT NULL
);


ALTER TABLE public.tipos_comprobante OWNER TO postgres;

--
-- TOC entry 251 (class 1259 OID 17595)
-- Name: tipos_comprobante_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tipos_comprobante_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tipos_comprobante_id_seq OWNER TO postgres;

--
-- TOC entry 5261 (class 0 OID 0)
-- Dependencies: 251
-- Name: tipos_comprobante_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tipos_comprobante_id_seq OWNED BY public.tipos_comprobante.id;


--
-- TOC entry 222 (class 1259 OID 17229)
-- Name: tipos_existencia; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tipos_existencia (
    id integer NOT NULL,
    codigo_sunat text NOT NULL,
    nombre text NOT NULL
);


ALTER TABLE public.tipos_existencia OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 17228)
-- Name: tipos_existencia_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tipos_existencia_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tipos_existencia_id_seq OWNER TO postgres;

--
-- TOC entry 5262 (class 0 OID 0)
-- Dependencies: 221
-- Name: tipos_existencia_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tipos_existencia_id_seq OWNED BY public.tipos_existencia.id;


--
-- TOC entry 254 (class 1259 OID 17654)
-- Name: tipos_operacion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tipos_operacion (
    id integer NOT NULL,
    codigo_sunat text NOT NULL,
    nombre text NOT NULL,
    tipo_movimiento text NOT NULL
);


ALTER TABLE public.tipos_operacion OWNER TO postgres;

--
-- TOC entry 253 (class 1259 OID 17653)
-- Name: tipos_operacion_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tipos_operacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tipos_operacion_id_seq OWNER TO postgres;

--
-- TOC entry 5263 (class 0 OID 0)
-- Dependencies: 253
-- Name: tipos_operacion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tipos_operacion_id_seq OWNED BY public.tipos_operacion.id;


--
-- TOC entry 226 (class 1259 OID 17263)
-- Name: tipos_tercero; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tipos_tercero (
    id integer NOT NULL,
    nombre text NOT NULL
);


ALTER TABLE public.tipos_tercero OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 17262)
-- Name: tipos_tercero_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tipos_tercero_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tipos_tercero_id_seq OWNER TO postgres;

--
-- TOC entry 5264 (class 0 OID 0)
-- Dependencies: 225
-- Name: tipos_tercero_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tipos_tercero_id_seq OWNED BY public.tipos_tercero.id;


--
-- TOC entry 220 (class 1259 OID 17216)
-- Name: unidades_medida; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.unidades_medida (
    id integer NOT NULL,
    nombre text NOT NULL
);


ALTER TABLE public.unidades_medida OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 17215)
-- Name: unidades_medida_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.unidades_medida_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.unidades_medida_id_seq OWNER TO postgres;

--
-- TOC entry 5265 (class 0 OID 0)
-- Dependencies: 219
-- Name: unidades_medida_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.unidades_medida_id_seq OWNED BY public.unidades_medida.id;


--
-- TOC entry 248 (class 1259 OID 17558)
-- Name: usuario_roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario_roles (
    usuario_id integer NOT NULL,
    rol_id integer NOT NULL
);


ALTER TABLE public.usuario_roles OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 17497)
-- Name: usuarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuarios (
    id integer NOT NULL,
    nombre text NOT NULL,
    email text NOT NULL,
    password_hash text NOT NULL,
    activo boolean DEFAULT true,
    creado_en timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    ultimo_login timestamp without time zone
);


ALTER TABLE public.usuarios OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 17496)
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuarios_id_seq OWNER TO postgres;

--
-- TOC entry 5266 (class 0 OID 0)
-- Dependencies: 241
-- Name: usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuarios_id_seq OWNED BY public.usuarios.id;


--
-- TOC entry 4966 (class 2604 OID 17368)
-- Name: areas id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.areas ALTER COLUMN id SET DEFAULT nextval('public.areas_id_seq'::regclass);


--
-- TOC entry 4968 (class 2604 OID 17394)
-- Name: centros_costo id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.centros_costo ALTER COLUMN id SET DEFAULT nextval('public.centros_costo_id_seq'::regclass);


--
-- TOC entry 4964 (class 2604 OID 17340)
-- Name: kardex id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kardex ALTER COLUMN id SET DEFAULT nextval('public.kardex_id_seq'::regclass);


--
-- TOC entry 4954 (class 2604 OID 17295)
-- Name: movimientos_cabecera id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_cabecera ALTER COLUMN id SET DEFAULT nextval('public.movimientos_cabecera_id_seq'::regclass);


--
-- TOC entry 4960 (class 2604 OID 17316)
-- Name: movimientos_detalle id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_detalle ALTER COLUMN id SET DEFAULT nextval('public.movimientos_detalle_id_seq'::regclass);


--
-- TOC entry 4975 (class 2604 OID 17531)
-- Name: permisos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permisos ALTER COLUMN id SET DEFAULT nextval('public.permisos_id_seq'::regclass);


--
-- TOC entry 4946 (class 2604 OID 17246)
-- Name: productos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.productos ALTER COLUMN id SET DEFAULT nextval('public.productos_id_seq'::regclass);


--
-- TOC entry 4967 (class 2604 OID 17381)
-- Name: proyectos id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.proyectos ALTER COLUMN id SET DEFAULT nextval('public.proyectos_id_seq'::regclass);


--
-- TOC entry 4976 (class 2604 OID 17579)
-- Name: refresh_tokens id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('public.refresh_tokens_id_seq'::regclass);


--
-- TOC entry 4973 (class 2604 OID 17517)
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- TOC entry 4952 (class 2604 OID 17279)
-- Name: terceros id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terceros ALTER COLUMN id SET DEFAULT nextval('public.terceros_id_seq'::regclass);


--
-- TOC entry 4978 (class 2604 OID 17599)
-- Name: tipos_comprobante id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_comprobante ALTER COLUMN id SET DEFAULT nextval('public.tipos_comprobante_id_seq'::regclass);


--
-- TOC entry 4945 (class 2604 OID 17232)
-- Name: tipos_existencia id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_existencia ALTER COLUMN id SET DEFAULT nextval('public.tipos_existencia_id_seq'::regclass);


--
-- TOC entry 4979 (class 2604 OID 17657)
-- Name: tipos_operacion id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_operacion ALTER COLUMN id SET DEFAULT nextval('public.tipos_operacion_id_seq'::regclass);


--
-- TOC entry 4951 (class 2604 OID 17266)
-- Name: tipos_tercero id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_tercero ALTER COLUMN id SET DEFAULT nextval('public.tipos_tercero_id_seq'::regclass);


--
-- TOC entry 4944 (class 2604 OID 17219)
-- Name: unidades_medida id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidades_medida ALTER COLUMN id SET DEFAULT nextval('public.unidades_medida_id_seq'::regclass);


--
-- TOC entry 4970 (class 2604 OID 17500)
-- Name: usuarios id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id SET DEFAULT nextval('public.usuarios_id_seq'::regclass);


--
-- TOC entry 5226 (class 0 OID 17365)
-- Dependencies: 236
-- Data for Name: areas; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.areas (id, nombre) FROM stdin;
1	PRUEBAAREA
2	LOGISTICA
3	MARKETING
4	RRHH
5	MANTENIMIENTO
6	LEGAL
7	CONTABILIDAD
8	COMERCIAL
9	TESORERIA
10	ADMINISTRACION
11	PROYECTOS
12	INFORMATICA O IT
\.


--
-- TOC entry 5230 (class 0 OID 17391)
-- Dependencies: 240
-- Data for Name: centros_costo; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.centros_costo (id, codigo, nombre, descripcion, activo) FROM stdin;
1	A000001	PRUEBA	EJEMPLO	t
2	AL0001	ALMACEN PRINCIPAL	PDR	t
3	M00004	UTILES DE ESCRITORIO	MARKETING	t
4	A00001	PERSONAL	ADMINISTRACION	t
5	A00002	VIATICOS	ADMINISTRACION	t
6	A00003	MOVILIDAD INTERNA	ADMINISTRACION	t
7	A00004	UTILES DE ESCRITORIO	ADMINISTRACION	t
8	A00005	UTILES DE LIMPIEZA	ADMINISTRACION	t
9	A00006	HERRAMIENTAS Y OTROS	ADMINISTRACION	t
10	A00007	EQUIPOS Y ACTIVOS NO DEPRECIABLES	ADMINISTRACION	t
11	A00008	HONORARIOS	ADMINISTRACION	t
12	A00009	GASTOS DE COBRANZA	ADMINISTRACION	t
13	A00010	GASTOS DE CONTABILIDAD	ADMINISTRACION	t
14	A00011	MANTENIMIENTO DE OFICINAS	ADMINISTRACION	t
15	A00012	ALQUILER DE OFICINAS	ADMINISTRACION	t
16	A00013	SERVICIOS BASICOS		t
17	A00014	MOBILIARIO		t
18	A00015	GASTOS DE RECURSOS HUMANOS		t
19	A00016	GASTOS DE ACCIONISTAS		t
20	A00017	GASTOS DE GERENCIA REPRESENTACION		t
21	A00018	GASTOS DE RECREACION		t
22	A00019	GASTOS DE OFICINA PUNTA DE BOMBON		t
23	A00020	GASTOS DE OFICINA MOQUEGUA		t
24	A00021	GASTOS C/S DOCUMENTACION		t
25	A00022	EQUIPOS E IMPLEMENTOS DE SISTEMAS		t
26	A00023	OTROS		t
27	A00024	SEGUROS		t
28	A00025	NUEVOS EMPRENDIMIENTOS		t
29	L00001	PERSONAL		t
30	L00002	VIATICOS		t
31	L00003	MOVILIDAD INTERNA		t
32	L00004	UTILES DE ESCRITORIO		t
33	L00005	EQUIPOS Y ACTIVOS NO DEPRECIABLES		t
34	L00006	HONORARIOS		t
35	L00007	MOBILIARIO		t
36	L00008	GASTOS NOTARIALES		t
37	L00009	GASTOS REGISTRALES		t
38	L00010	GASTOS MUNICIPALES		t
39	L00011	GASTOS C/S DOCUMENTACION		t
40	L00012	OTROS		t
41	F00001	PERSONAL		t
42	F00002	VIATICOS		t
43	F00003	HONORARIOS		t
44	F00004	INTERESES SF		t
45	F00005	INTERESES OTROS		t
46	F00006	COMISIONES MEDIOS DE PAGO		t
47	F00007	COMISIONES Y OTROS BANCARIOS		t
48	F00008	ITF		t
49	F00009	GASTOS C/S DOCUMENTACION		t
50	F00010	OTROS		t
51	V00001	PERSONAL		t
52	V00002	VIATICOS		t
53	V00003	MOVILIDAD INTERNA		t
54	V00004	UTILES DE ESCRITORIO		t
55	V00005	EQUIPOS Y ACTIVOS NO DEPRECIABLES		t
56	V00006	HONORARIOS		t
57	V00007	MOBILIARIO		t
58	V00008	MOVILIDAD DE CLIENTES		t
59	V00009	OBSEQUIOS		t
60	V00010	UNIFORMES-FOTOCHECK		t
61	V00011	SERVICIOS VARIOS		t
62	V00012	GASTOS C/S DOCUMENTACION		t
63	V00013	OTROS		t
64	V00014	ALQUILER DE OFICINAS		t
65	V00015	SERVICIOS BASICOS		t
66	V00016	SEGUROS		t
67	V00017	COMISIONES		t
68	M00001	PERSONAL		t
69	M00002	VIATICOS		t
70	M00003	MOVILIDAD INTERNA		t
71	M00005	EQUIPOS Y ACTIVOS NO DEPRECIABLES		t
72	M00006	HONORARIOS		t
73	M00007	MERCHANDISING		t
74	M00008	PAPELERIA, VOLANTES DUPTICOS, BROCHURE U OTROS		t
75	M00009	PANELERIA		t
76	M00010	FERIAS		t
77	M00011	REDES		t
78	M00012	AUDIOVISUAL		t
79	M00013	PLUMAS Y MANZANEROS		t
80	M00014	ALFOMBRA ROJA		t
81	M00015	FULL DAYS Y OTROS EVENTOS		t
82	M00016	GASTOS C/S DOCUMENTACION		t
83	M00017	OTROS		t
84	M00018	SEGUROS		t
85	M00019	IMAGEN PUBLICITARIA		t
86	P00100	ADM DE PROYECTO - OTROS		t
87	P00101	ADM DE PROYECTO - PERSONAL		t
88	P00102	ADM DE PROYECTO - VIATICOS		t
89	P00103	ADM DE PROYECTO - MOVILIDAD INTERNA		t
90	P00104	ADM DE PROYECTO - UTILES DE ESCRITORIO		t
91	P00105	ADM DE PROYECTO - EQUIPOS Y ACTIVOS NO DEPRECIABLES		t
92	P00106	ADM DE PROYECTO - ASESORIA TECNICA		t
93	P00107	ADM DE PROYECTO - SERVICIOS BASICOS		t
94	P00108	ADM DE PROYECTO - MOBILIARIO		t
95	P00109	ADM DE PROYECTO - EPPS Y UNIFORMES		t
96	P00110	ADM DE PROYECTO - HERRAMIENTAS Y SIMILARES		t
97	P00111	ADM DE PROYECTO - GASTOS ADMINISTRATIVOS DIVERSOS		t
98	P00113	ADM DE PROYECTO - SEGUROS		t
100	P00114	ADM DE PROYECTO - ALQUILER DE OFICINAS		t
101	P00115	ADM DE PROYECTO - GASTOS GENERALES DE OBRA		t
102	P00116	ADM DE PROYECTO - SUPERVISION DE OBRA		t
103	P00201	TERRENO-COMPRA DE TERRENO		t
104	P00202	TERRENO-GASTOS REGISTRALES Y NOTARIALES		t
105	P00204	TERRENO-SANEAMIENTO FISICO LEGAL		t
106	P00205	TERRENO-IMPUESTO (PREDIAL Y ARBITRIOS MUNICIPALES)		t
107	P00207	TERRENO-ALCABALA		t
108	P00208	TERRENO- OTROS		t
109	P00301	LICENCIAS Y TITULACION - ESTUDIOS PREVIOS		t
110	P00302	LICENCIAS Y TITULACION - EXP. HABILITACION URBANA		t
111	P00303	LICENCIAS Y TITULACION - CAMBIO DE ZONFICACION		t
112	P00304	LICENCIAS Y TITULACION - REDENCION DE APORTES		t
113	P00305	LICENCIAS Y TITULACION - RECEPCION Y CONFORMIDAD DE OBRAS		t
114	P00306	COMISION TECNICA Y SUP. MUNICIPAL		t
115	P00307	LICENCIAS Y TITULACION - PAGO DE LICENCIA		t
116	P00314	LICENCIAS Y TITULACION - OTROS		t
117	P00401	PRE-CONSTRUCCION- CERCO PERIMETRICO		t
118	P00402	PRE-CONSTRUCCION-PORTICOS		t
119	P00403	PRE-CONSTRUCCION- PUENTES/PONTONES		t
120	P00404	PRE-CONSTRUCCION- VIAS DE ACCESO		t
121	P00406	PRE-CONSTRUCCION- PAISAJISMO		t
122	P00407	PRE-CONSTRUCCION-MOVIMIENTO DE TIERRAS		t
123	P00408	PRE-CONSTRUCCION- RED DE RIEGO INICIAL		t
124	P00409	PRE-CONSTRUCCION-TRABAJOS PRELIMINARES DE OBRA		t
125	P00410	PRE-CONSTRUCCION-OTROS		t
126	P00411	PRE-CONSTRUCCION-OBRAS PROVISIONALES, SEGURIDAD Y CALIDAD		t
127	P00501	CONSTRUCCION-VEREDAS, BERMAS Y SARDINALES		t
128	P00502	CONSTRUCCION-RED DE AGUA		t
129	P00503	CONSTRUCCION-RED DE DESAGUE		t
130	P00504	CONSTRUCCION-RED ELECTRICA		t
131	P00505	CONSTRUCCION-ALAMEDA		t
132	P00506	CONSTRUCCION-PARQUES		t
133	P00507	CONSTRUCCION-PTAR		t
134	P00508	CONSTRUCCION-TANQUE ELEVADO		t
135	P00509	CONSTRUCCION-CISTERNA		t
136	P00510	CONSTRUCCION-SISTEMA DE IMPULSION		t
137	P00511	CONSTRUCCION-POZO		t
138	P00512	CONSTRUCCION-RED DE RIEGO		t
139	P00513	CONSTRUCCION-OTROS		t
140	P00514	CONSTRUCCION-ACOMETIDAS DE AGUA Y DESAGUE		t
141	P00515	CONSTRUCCION-PAVIMENTOS VIAL (PISTAS Y VIAS NO PAVIMENTADAS		t
142	P00601	AMENITIES- PARQUE RECREATIVO		t
143	P00602	AMENITIES-CLUB HOUSE		t
144	P00603	AMENITIES-PISCINA AGUA		t
145	P00604	AMENITIES-CANCHA DE GRASS SINTETICO		t
146	P00605	AMENITIES-GIMNASIO		t
147	P00606	AMENITIES-PISCINA ARENA		t
148	P00607	AMENITIES-CANCHA DE GOLF		t
149	P00608	AMENITIES-MODULO DE SERVICIOS HIGIENICOS		t
150	P00609	AMENITIES-CANCHA DE FRONTON		t
151	P00610	AMENITIES-CANCHA DE VOLEIBOL		t
152	P00611	AMENITIES-ZONA DE PARRILLAS		t
153	P00612	AMENITIES-OTROS		t
154	P00701	POST-CONST.-SERV POST VENTA		t
155	P00702	POST-CONST.-MANT PARQUES Y JARDINES		t
156	P00703	POST-CONST.-MANT. INMUEBLES		t
157	P00704	POST-CONST.-ENTREGA A CLIENTES		t
158	P00705	POST-CONST.- MANT. EQUIPOS		t
159	P00708	POST-CONST.-REGLAMENTO INTERNO		t
160	P00709	POST-CONST.-MANT. RED DE RIEGO		t
161	P00710	POST-CONST.-OTROS		t
162	V00018	FERIAS Y ACTIVACIONES		t
163	V00019	IMPLEMENTACION STAND		t
164	M00020	SERVICIOS VARIOS		t
165	AL0002	ALMACEN SECUNDARIO	PDR	t
166	AL0003	ALMACEN TERCIARIO	PDR	t
167	AL0004	ALMACEN EN LOGISTICA		t
\.


--
-- TOC entry 5224 (class 0 OID 17337)
-- Dependencies: 234
-- Data for Name: kardex; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.kardex (id, producto_id, movimiento_detalle_id, fecha, tipo_operacion, cantidad, costo_unitario, costo_total, saldo_cantidad, saldo_costo_unitario, saldo_costo_total) FROM stdin;
1	1	1	2026-05-20 14:42:50.423995	ENTRADA	99	15	1485	99	15	1485
2	1	1	2026-05-20 15:17:07.878462	ANULACION ENTRADA	-99	15	-1485	0	15	0
3	77	2	2026-05-21 12:46:14.893713	ENTRADA	22	0	0	22	0	0
4	77	2	2026-05-21 13:03:38.717003	ANULACION ENTRADA	-22	0	0	0	0	0
5	77	3	2026-05-21 13:05:42.468177	ENTRADA	12	0	0	12	0	0
6	77	4	2026-05-21 13:09:04.145738	SALIDA	-2	0	0	10	0	0
7	78	5	2026-05-22 17:10:22.647283	ENTRADA	2	0	0	2	0	0
8	79	6	2026-05-22 17:10:22.647283	ENTRADA	3	0	0	3	0	0
9	80	7	2026-05-22 17:10:22.647283	ENTRADA	31	0	0	31	0	0
10	81	8	2026-05-22 17:10:22.647283	ENTRADA	5	0	0	5	0	0
11	82	9	2026-05-22 17:10:22.647283	ENTRADA	4	0	0	4	0	0
12	83	10	2026-05-22 17:10:22.647283	ENTRADA	7	0	0	7	0	0
13	84	11	2026-05-22 17:10:22.647283	ENTRADA	1	0	0	1	0	0
14	85	12	2026-05-22 17:10:22.647283	ENTRADA	8	0	0	8	0	0
15	86	13	2026-05-22 17:10:22.647283	ENTRADA	1	0	0	1	0	0
16	87	14	2026-05-22 17:10:22.647283	ENTRADA	2	0	0	2	0	0
17	88	15	2026-05-22 17:10:22.647283	ENTRADA	3	0	0	3	0	0
18	89	16	2026-05-22 17:10:22.647283	ENTRADA	2	0	0	2	0	0
19	90	17	2026-05-22 17:10:22.647283	ENTRADA	24	0	0	24	0	0
20	91	18	2026-05-22 17:10:22.647283	ENTRADA	2	0	0	2	0	0
21	92	19	2026-05-22 17:10:22.647283	ENTRADA	1	0	0	1	0	0
22	98	20	2026-05-22 17:10:22.647283	ENTRADA	2	0	0	2	0	0
23	94	21	2026-05-22 17:10:22.647283	ENTRADA	4	0	0	4	0	0
24	95	22	2026-05-22 17:10:22.647283	ENTRADA	3	0	0	3	0	0
25	96	23	2026-05-22 17:10:22.647283	ENTRADA	13	0	0	13	0	0
26	97	24	2026-05-22 17:10:22.647283	ENTRADA	9	0	0	9	0	0
27	732	25	2026-05-22 17:10:22.647283	ENTRADA	4	0	0	4	0	0
28	733	26	2026-05-22 17:10:22.647283	ENTRADA	2	0	0	2	0	0
29	734	27	2026-05-22 17:10:22.647283	ENTRADA	7	0	0	7	0	0
30	735	28	2026-05-22 17:10:22.647283	ENTRADA	10	0	0	10	0	0
31	93	29	2026-05-22 17:10:22.647283	ENTRADA	2.5	0	0	2.5	0	0
32	93	30	2026-05-25 11:22:06.772049	SALIDA	-2.5	0	0	0	0	0
33	734	31	2026-05-25 11:22:06.772049	SALIDA	-1	0	0	6	0	0
34	735	32	2026-05-25 11:22:06.772049	SALIDA	-1	0	0	9	0	0
35	87	33	2026-05-25 11:22:06.772049	SALIDA	-1	0	0	1	0	0
36	79	34	2026-05-25 11:22:06.772049	SALIDA	-1	0	0	2	0	0
37	95	35	2026-05-25 11:22:06.772049	SALIDA	-2	0	0	1	0	0
38	94	36	2026-05-25 11:22:06.772049	SALIDA	-1	0	0	3	0	0
39	77	37	2026-05-25 14:21:08.297925	SALIDA	-1	0	0	9	0	0
40	77	4	2026-05-25 16:22:36.84012	ANULACION SALIDA	2	0	0	11	0	0
41	1	38	2026-05-25 16:56:25.450956	ENTRADA	2	0	0	2	0	0
42	3	39	2026-05-25 16:56:25.450956	ENTRADA	72	0	0	72	0	0
43	4	40	2026-05-25 16:56:25.450956	ENTRADA	213	0	0	213	0	0
44	5	41	2026-05-25 16:56:25.450956	ENTRADA	144	0	0	144	0	0
45	630	42	2026-05-25 16:56:25.450956	ENTRADA	4	0	0	4	0	0
46	7	43	2026-05-25 16:56:25.450956	ENTRADA	4	0	0	4	0	0
47	8	44	2026-05-25 16:56:25.450956	ENTRADA	5	0	0	5	0	0
48	9	45	2026-05-25 16:56:25.450956	ENTRADA	9	0	0	9	0	0
49	10	46	2026-05-25 16:56:25.450956	ENTRADA	0	0	0	0	0	0
50	11	47	2026-05-25 16:56:25.450956	ENTRADA	0	0	0	0	0	0
51	12	48	2026-05-25 16:56:25.450956	ENTRADA	0	0	0	0	0	0
52	13	49	2026-05-25 16:56:25.450956	ENTRADA	1	0	0	1	0	0
53	14	50	2026-05-25 16:56:25.450956	ENTRADA	1	0	0	1	0	0
54	15	51	2026-05-25 16:56:25.450956	ENTRADA	0	0	0	0	0	0
55	16	52	2026-05-25 16:56:25.450956	ENTRADA	1	0	0	1	0	0
56	17	53	2026-05-25 16:56:25.450956	ENTRADA	1	0	0	1	0	0
57	18	54	2026-05-25 16:56:25.450956	ENTRADA	1	0	0	1	0	0
58	19	55	2026-05-25 16:56:25.450956	ENTRADA	1	0	0	1	0	0
59	20	56	2026-05-25 16:56:25.450956	ENTRADA	85	0	0	85	0	0
60	21	57	2026-05-25 16:56:25.450956	ENTRADA	21	0	0	21	0	0
61	22	58	2026-05-25 16:56:25.450956	ENTRADA	15	0	0	15	0	0
62	23	59	2026-05-25 16:56:25.450956	ENTRADA	25	0	0	25	0	0
63	24	60	2026-05-25 16:56:25.450956	ENTRADA	10	0	0	10	0	0
64	25	61	2026-05-25 16:56:25.450956	ENTRADA	24	0	0	24	0	0
65	26	62	2026-05-25 16:56:25.450956	ENTRADA	17	0	0	17	0	0
66	27	63	2026-05-25 16:56:25.450956	ENTRADA	16	0	0	16	0	0
67	28	64	2026-05-25 16:56:25.450956	ENTRADA	7	0	0	7	0	0
68	29	65	2026-05-25 16:56:25.450956	ENTRADA	2	0	0	2	0	0
69	30	66	2026-05-25 16:56:25.450956	ENTRADA	14	0	0	14	0	0
70	31	67	2026-05-25 16:56:25.450956	ENTRADA	10	0	0	10	0	0
71	32	68	2026-05-25 17:15:21.16148	ENTRADA	12	0	0	12	0	0
72	33	69	2026-05-25 17:15:21.16148	ENTRADA	11	0	0	11	0	0
73	34	70	2026-05-25 17:15:21.16148	ENTRADA	11	0	0	11	0	0
74	35	71	2026-05-25 17:15:21.16148	ENTRADA	2	0	0	2	0	0
75	38	72	2026-05-25 17:15:21.16148	ENTRADA	5	0	0	5	0	0
76	39	73	2026-05-25 17:15:21.16148	ENTRADA	14	0	0	14	0	0
77	40	74	2026-05-25 17:15:21.16148	ENTRADA	3	0	0	3	0	0
78	41	75	2026-05-25 17:15:21.16148	ENTRADA	2	0	0	2	0	0
79	42	76	2026-05-25 17:15:21.16148	ENTRADA	50	0	0	50	0	0
80	43	77	2026-05-25 17:15:21.16148	ENTRADA	16	0	0	16	0	0
81	44	78	2026-05-25 17:15:21.16148	ENTRADA	10	0	0	10	0	0
82	45	79	2026-05-25 17:15:21.16148	ENTRADA	29	0	0	29	0	0
83	46	80	2026-05-25 17:15:21.16148	ENTRADA	7	0	0	7	0	0
84	48	81	2026-05-25 17:15:21.16148	ENTRADA	7	0	0	7	0	0
85	49	82	2026-05-25 17:15:21.16148	ENTRADA	6	0	0	6	0	0
86	50	83	2026-05-25 17:15:21.16148	ENTRADA	103	0	0	103	0	0
87	51	84	2026-05-25 17:15:21.16148	ENTRADA	109	0	0	109	0	0
88	52	85	2026-05-25 17:15:21.16148	ENTRADA	2	0	0	2	0	0
89	53	86	2026-05-25 17:15:21.16148	ENTRADA	1	0	0	1	0	0
90	54	87	2026-05-25 17:15:21.16148	ENTRADA	1	0	0	1	0	0
91	55	88	2026-05-25 17:15:21.16148	ENTRADA	2	0	0	2	0	0
92	56	89	2026-05-25 17:15:21.16148	ENTRADA	10	0	0	10	0	0
93	57	90	2026-05-25 17:15:21.16148	ENTRADA	1	0	0	1	0	0
94	58	91	2026-05-25 17:15:21.16148	ENTRADA	3	0	0	3	0	0
95	59	92	2026-05-25 17:15:21.16148	ENTRADA	3	0	0	3	0	0
96	60	93	2026-05-25 17:15:21.16148	ENTRADA	7	0	0	7	0	0
97	61	94	2026-05-25 17:15:21.16148	ENTRADA	283	0	0	283	0	0
98	62	95	2026-05-25 17:25:00.76015	ENTRADA	8	0	0	8	0	0
99	63	96	2026-05-25 17:25:00.76015	ENTRADA	3	0	0	3	0	0
100	64	97	2026-05-25 17:25:00.76015	ENTRADA	1	0	0	1	0	0
101	65	98	2026-05-25 17:25:00.76015	ENTRADA	3	0	0	3	0	0
102	690	99	2026-05-25 17:25:00.76015	ENTRADA	74	0	0	74	0	0
103	691	100	2026-05-25 17:25:00.76015	ENTRADA	60	0	0	60	0	0
104	692	101	2026-05-25 17:25:00.76015	ENTRADA	60	0	0	60	0	0
105	693	102	2026-05-25 17:25:00.76015	ENTRADA	5	0	0	5	0	0
106	694	103	2026-05-25 17:25:00.76015	ENTRADA	6	0	0	6	0	0
107	695	104	2026-05-25 17:25:00.76015	ENTRADA	3	0	0	3	0	0
108	696	105	2026-05-25 17:25:00.76015	ENTRADA	1	0	0	1	0	0
109	697	106	2026-05-25 17:25:00.76015	ENTRADA	2	0	0	2	0	0
110	698	107	2026-05-25 17:25:00.76015	ENTRADA	1	0	0	1	0	0
111	699	108	2026-05-25 17:25:00.76015	ENTRADA	3	0	0	3	0	0
112	700	109	2026-05-25 17:25:00.76015	ENTRADA	2	0	0	2	0	0
113	701	110	2026-05-25 17:25:00.76015	ENTRADA	8	0	0	8	0	0
114	702	111	2026-05-25 17:25:00.76015	ENTRADA	18	0	0	18	0	0
115	703	112	2026-05-25 17:25:00.76015	ENTRADA	1	0	0	1	0	0
116	6	113	2026-05-25 17:25:00.76015	ENTRADA	4	0	0	4	0	0
117	706	114	2026-05-25 17:25:00.76015	ENTRADA	3	0	0	3	0	0
118	707	115	2026-05-25 17:25:00.76015	ENTRADA	3	0	0	3	0	0
119	708	116	2026-05-25 17:25:00.76015	ENTRADA	1	0	0	1	0	0
120	42	117	2026-05-26 15:28:18.447053	SALIDA	-1	0	0	49	0	0
121	103	120	2026-05-27 13:57:45.432599	ENTRADA	60	0	0	60	0	0
122	104	121	2026-05-27 13:57:45.432599	ENTRADA	70	0	0	70	0	0
123	107	122	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
124	108	123	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
125	109	124	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
126	110	125	2026-05-27 13:57:45.432599	ENTRADA	3	0	0	3	0	0
127	111	126	2026-05-27 13:57:45.432599	ENTRADA	5	0	0	5	0	0
128	112	127	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
129	113	128	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
130	115	129	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
131	116	130	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
132	117	131	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
133	118	132	2026-05-27 13:57:45.432599	ENTRADA	3	0	0	3	0	0
134	119	133	2026-05-27 13:57:45.432599	ENTRADA	2	0	0	2	0	0
135	120	134	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
136	121	135	2026-05-27 13:57:45.432599	ENTRADA	6	0	0	6	0	0
137	755	136	2026-05-27 13:57:45.432599	ENTRADA	2	0	0	2	0	0
138	757	137	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
139	758	138	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
140	759	139	2026-05-27 13:57:45.432599	ENTRADA	1	0	0	1	0	0
141	849	200	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
142	850	201	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
143	851	202	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
144	852	203	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
145	853	204	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
146	854	205	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
147	855	206	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
148	856	207	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
149	857	208	2026-05-27 16:13:16.679964	ENTRADA	6	0	0	6	0	0
150	858	209	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
151	859	210	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
152	860	211	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
153	861	212	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
154	862	213	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
155	863	214	2026-05-27 16:13:16.679964	ENTRADA	4	0	0	4	0	0
156	864	215	2026-05-27 16:13:16.679964	ENTRADA	4	0	0	4	0	0
157	865	216	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
158	866	217	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
159	867	218	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
160	868	219	2026-05-27 16:13:16.679964	ENTRADA	4	0	0	4	0	0
161	869	220	2026-05-27 16:13:16.679964	ENTRADA	2	0	0	2	0	0
162	870	221	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
163	871	222	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
164	872	223	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
165	873	224	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
166	874	225	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
167	875	226	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
168	876	227	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
169	877	228	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
170	879	229	2026-05-27 16:13:16.679964	ENTRADA	1	0	0	1	0	0
171	855	230	2026-05-28 09:25:53.952304	SALIDA	-1	0	0	0	0	0
172	42	231	2026-05-28 09:44:18.742197	SALIDA	-1	0	0	48	0	0
173	90	232	2026-05-28 10:05:47.613194	SALIDA	-2	0	0	22	0	0
174	42	233	2026-05-28 17:59:37.49849	SALIDA	-2	0	0	46	0	0
175	3	234	2026-06-01 11:19:01.010088	SALIDA	-6	0	0	66	0	0
176	77	235	2026-06-01 11:19:01.010088	SALIDA	-5	0	0	6	0	0
177	64	236	2026-06-01 11:19:01.010088	SALIDA	-1	0	0	0	0	0
178	697	237	2026-06-01 11:19:01.010088	SALIDA	-1	0	0	1	0	0
179	735	238	2026-06-01 11:26:02.190531	SALIDA	-4	0	0	5	0	0
180	77	239	2026-06-01 11:42:04.900892	SALIDA	-1	0	0	5	0	0
181	703	240	2026-06-01 12:39:00.047543	SALIDA	-1	0	0	0	0	0
182	3	241	2026-06-01 12:39:00.047543	SALIDA	-1	0	0	65	0	0
183	104	242	2026-06-01 13:01:48.610941	SALIDA	-1	0	0	69	0	0
184	104	243	2026-06-01 13:04:13.637734	SALIDA	-1	0	0	68	0	0
185	880	244	2026-06-02 11:49:49.40787	ENTRADA	1	0	0	1	0	0
186	880	245	2026-06-02 11:56:30.335743	SALIDA	-1	0	0	0	0	0
187	90	246	2026-06-03 09:39:48.342145	SALIDA	-1	0	0	21	0	0
188	849	247	2026-06-03 11:06:38.808902	SALIDA	-1	0	0	0	0	0
189	852	248	2026-06-03 11:06:38.808902	SALIDA	-1	0	0	0	0	0
190	859	249	2026-06-03 11:06:38.808902	SALIDA	-1	0	0	0	0	0
191	871	250	2026-06-03 11:06:38.808902	SALIDA	-1	0	0	0	0	0
192	875	251	2026-06-03 11:06:38.808902	SALIDA	-1	0	0	0	0	0
193	877	252	2026-06-03 11:06:38.808902	SALIDA	-1	0	0	0	0	0
194	870	253	2026-06-03 11:06:38.808902	SALIDA	-1	0	0	0	0	0
195	77	254	2026-06-05 14:06:04.893113	SALIDA	-3	0	0	2	0	0
196	85	255	2026-06-08 15:07:23.052095	SALIDA	-2	0	0	6	0	0
197	88	256	2026-06-08 15:07:23.052095	SALIDA	-1	0	0	2	0	0
198	90	257	2026-06-09 09:30:47.101967	SALIDA	-1	0	0	20	0	0
199	90	258	2026-06-09 09:32:47.399942	SALIDA	-4	0	0	16	0	0
200	1	259	2026-06-09 11:26:22.254874	SALIDA	-1	0	0	1	0	0
201	61	260	2026-06-09 16:15:14.837404	SALIDA	-10	0	0	273	0	0
202	900	261	2026-06-11 15:16:23.877952	ENTRADA	20	2.2881	45.762	20	2.2881	45.762
203	87	262	2026-06-11 15:16:23.877952	ENTRADA	8	14.2373	113.8984	9	12.655377	113.8984
204	901	263	2026-06-11 15:16:23.877952	ENTRADA	4	11.3305	45.322	4	11.3305	45.322
205	85	264	2026-06-11 15:16:23.877952	ENTRADA	6	7.2034	43.2204	12	3.6017	43.2204
206	735	265	2026-06-11 15:16:23.877952	ENTRADA	20	3.2203	64.406	25	2.57624	64.406
207	84	266	2026-06-11 15:30:31.307364	ENTRADA	2	21.1864	42.3728	3	14.124267	42.3728
208	907	267	2026-06-11 15:30:31.307364	ENTRADA	3	5.5085	16.5255	3	5.5085	16.5255
209	902	268	2026-06-11 15:30:31.307364	ENTRADA	6	2.5424	15.2544	6	2.5424	15.2544
210	86	269	2026-06-11 15:30:31.307364	ENTRADA	24	1.024	24.576	25	0.98304	24.576
211	903	270	2026-06-11 15:30:31.307364	ENTRADA	6	15.2542	91.5252	6	15.2542	91.5252
212	915	271	2026-06-11 15:30:31.307364	ENTRADA	15	3.6723	55.0845	15	3.6723	55.0845
213	904	272	2026-06-11 15:30:31.307364	ENTRADA	3	25.4237	76.2711	3	25.4237	76.2711
214	940	273	2026-06-11 15:30:31.307364	ENTRADA	6	15.2542	91.5252	6	15.2542	91.5252
215	78	274	2026-06-11 15:30:31.307364	ENTRADA	2	11.0169	22.0338	4	5.50845	22.0338
216	905	275	2026-06-11 15:30:31.307364	ENTRADA	8	15.2542	122.0336	8	15.2542	122.0336
217	906	276	2026-06-11 15:30:31.307364	ENTRADA	3	6.3559	19.0677	3	6.3559	19.0677
218	940	277	2026-06-11 16:44:45.899534	SALIDA	-1	15.2542	-15.2542	5	15.2542	76.271
219	86	278	2026-06-11 16:44:45.899534	SALIDA	-6	0.98304	-5.89824	19	0.98304	18.67776
220	940	279	2026-06-11 17:21:46.487232	SALIDA	-1	15.2542	-15.2542	4	15.2542	61.0168
221	904	280	2026-06-11 17:21:46.487232	SALIDA	-1	25.4237	-25.4237	2	25.4237	50.8474
222	23	281	2026-06-15 16:44:16.1001	SALIDA	-1	0	0	24	0	0
223	46	282	2026-06-16 10:37:31.963016	SALIDA	-1	0	0	6	0	0
224	699	283	2026-06-16 10:37:31.963016	SALIDA	-1	0	0	2	0	0
225	698	284	2026-06-16 10:37:31.963016	SALIDA	-1	0	0	0	0	0
226	941	285	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
227	942	286	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
228	943	287	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
229	944	288	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
230	945	289	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
231	946	290	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
232	947	291	2026-06-16 15:55:57.86327	ENTRADA	3	0	0	3	0	0
233	948	292	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
234	949	293	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
235	950	294	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
236	951	295	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
237	952	296	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
238	953	297	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
239	954	298	2026-06-16 15:55:57.86327	ENTRADA	2	0	0	2	0	0
240	955	299	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
241	956	300	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
242	957	301	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
243	958	302	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
244	959	303	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
245	960	304	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
246	961	305	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
247	962	306	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
248	963	307	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
249	964	308	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
250	965	309	2026-06-16 15:55:57.86327	ENTRADA	1	0	0	1	0	0
251	967	310	2026-06-16 16:03:58.498786	ENTRADA	2	0	0	2	0	0
252	968	311	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
253	969	312	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
254	970	313	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
255	971	314	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
256	972	315	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
257	973	316	2026-06-16 16:03:58.498786	ENTRADA	4	0	0	4	0	0
258	974	317	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
259	975	318	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
260	976	319	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
261	977	320	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
262	978	321	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
263	979	322	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
264	980	323	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
265	981	324	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
266	982	325	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
267	983	326	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
268	984	327	2026-06-16 16:03:58.498786	ENTRADA	2	0	0	2	0	0
269	985	328	2026-06-16 16:03:58.498786	ENTRADA	2	0	0	2	0	0
270	986	329	2026-06-16 16:03:58.498786	ENTRADA	2	0	0	2	0	0
271	987	330	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
272	988	331	2026-06-16 16:03:58.498786	ENTRADA	5	0	0	5	0	0
273	989	332	2026-06-16 16:03:58.498786	ENTRADA	4	0	0	4	0	0
274	990	333	2026-06-16 16:03:58.498786	ENTRADA	3	0	0	3	0	0
275	991	334	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
276	992	335	2026-06-16 16:03:58.498786	ENTRADA	1	0	0	1	0	0
277	77	336	2026-06-16 16:30:21.302535	SALIDA	-1	0	0	1	0	0
278	3	337	2026-06-16 17:42:10.995043	SALIDA	-1	0	0	64	0	0
279	95	338	2026-06-16 17:51:03.697311	SALIDA	-1	0	0	0	0	0
280	987	339	2026-06-17 10:01:47.345276	SALIDA	-1	0	0	0	0	0
281	986	340	2026-06-17 10:01:47.345276	SALIDA	-1	0	0	1	0	0
282	985	341	2026-06-17 10:01:47.345276	SALIDA	-1	0	0	1	0	0
283	984	342	2026-06-17 10:01:47.345276	SALIDA	-1	0	0	1	0	0
284	880	343	2026-06-17 11:20:09.905713	ENTRADA	1	200	200	1	200	200
285	880	344	2026-06-17 11:41:21.7042	SALIDA	-1	200	-200	0	200	0
286	10	345	2026-06-17 12:29:27.437251	ENTRADA	6	0.9746	5.8476	6	0.9746	5.8476
287	11	346	2026-06-17 12:29:27.437251	ENTRADA	6	1.6949	10.1694	6	1.6949	10.1694
288	13	347	2026-06-17 12:29:27.437251	ENTRADA	6	1.6949	10.1694	7	1.4527714	10.1694
289	15	348	2026-06-17 12:29:27.437251	ENTRADA	6	1.6949	10.1694	6	1.6949	10.1694
290	16	349	2026-06-17 12:29:27.437251	ENTRADA	4	2.5424	10.1696	5	2.03392	10.1696
291	17	350	2026-06-17 12:29:27.437251	ENTRADA	4	2.5424	10.1696	5	2.03392	10.1696
292	18	351	2026-06-17 12:29:27.437251	ENTRADA	4	2.5424	10.1696	5	2.03392	10.1696
293	19	352	2026-06-17 12:29:27.437251	ENTRADA	4	2.5424	10.1696	5	2.03392	10.1696
294	59	353	2026-06-17 12:29:27.437251	ENTRADA	3	6.6102	19.8306	6	3.3051	19.8306
295	700	354	2026-06-17 12:29:27.437251	ENTRADA	8	4.1102	32.8816	10	3.28816	32.8816
296	703	355	2026-06-17 12:29:27.437251	ENTRADA	8	3.3051	26.4408	8	3.3051	26.4408
297	705	356	2026-06-17 12:29:27.437251	ENTRADA	8	3.3051	26.4408	8	3.3051	26.4408
298	709	357	2026-06-17 12:29:27.437251	ENTRADA	12	0.8475	10.17	12	0.8475	10.17
299	994	358	2026-06-17 12:29:27.437251	ENTRADA	3	7.9661	23.8983	3	7.9661	23.8983
300	995	359	2026-06-17 17:37:09.643383	ENTRADA	6	3.5169	21.1014	6	3.5169	21.1014
301	77	360	2026-06-18 09:40:48.349789	SALIDA	-1	0	0	0	0	0
302	994	361	2026-06-18 09:40:48.349789	SALIDA	-1	7.9661	-7.9661	2	7.9661	15.9322
303	43	362	2026-06-18 09:40:48.349789	SALIDA	-1	0	0	15	0	0
304	995	363	2026-06-18 09:40:48.349789	SALIDA	-1	3.5169	-3.5169	5	3.5169	17.5845
305	709	364	2026-06-18 09:40:48.349789	SALIDA	-1	0.8475	-0.8475	11	0.8475	9.3225
306	1000	365	2026-06-18 15:01:19.982997	ENTRADA	100	8.6864	868.64	100	8.6864	868.64
307	996	366	2026-06-18 15:16:42.955646	ENTRADA	60	2.7034	162.204	60	2.7034	162.204
308	997	367	2026-06-18 15:16:42.955646	ENTRADA	3	2.2203	6.6609	3	2.2203	6.6609
309	998	368	2026-06-18 15:16:42.955646	ENTRADA	2	7.0593	14.1186	2	7.0593	14.1186
310	53	369	2026-06-18 15:16:42.955646	ENTRADA	2	1.3983	2.7966	3	0.9322	2.7966
311	54	370	2026-06-18 15:16:42.955646	ENTRADA	2	1.3983	2.7966	3	0.9322	2.7966
312	1003	371	2026-06-18 15:16:42.955646	ENTRADA	72	3.6931	265.9032	72	3.6931	265.9032
313	690	372	2026-06-18 15:16:42.955646	ENTRADA	1	2.7627	2.7627	75	0.036836	2.7627
314	999	373	2026-06-18 15:16:42.955646	ENTRADA	10	0.9161	9.161	10	0.9161	9.161
315	1001	374	2026-06-18 15:16:42.955646	ENTRADA	24	0.8651	20.7624	24	0.8651	20.7624
316	1002	375	2026-06-18 15:16:42.955646	ENTRADA	50	0.3027	15.135	50	0.3027	15.135
317	1000	376	2026-06-18 15:28:05.767369	SALIDA	-4	8.6864	-34.7456	96	8.6864	833.8944
318	694	377	2026-06-18 15:28:05.767369	SALIDA	-3	0	0	3	0	0
319	709	378	2026-06-18 15:28:05.767369	SALIDA	-1	0.8475	-0.8475	10	0.8475	8.475
320	999	379	2026-06-18 15:28:05.767369	SALIDA	-1	0.9161	-0.9161	9	0.9161	8.2449
321	49	380	2026-06-18 15:28:05.767369	SALIDA	-1	0	0	5	0	0
322	1004	381	2026-06-18 16:03:30.948767	ENTRADA	1	22.0339	22.0339	1	22.0339	22.0339
323	991	382	2026-06-18 16:38:53.0911	SALIDA	-1	0	0	0	0	0
324	990	383	2026-06-18 16:38:53.0911	SALIDA	-3	0	0	0	0	0
325	989	384	2026-06-18 16:38:53.0911	SALIDA	-3	0	0	1	0	0
326	988	385	2026-06-18 16:38:53.0911	SALIDA	-3	0	0	2	0	0
327	1004	386	2026-06-18 16:38:53.0911	SALIDA	-1	22.0339	-22.0339	0	22.0339	0
328	1000	387	2026-06-18 16:38:53.0911	SALIDA	-4	8.6864	-34.7456	92	8.6864	799.1488
329	1002	388	2026-06-18 16:38:53.0911	SALIDA	-7	0.3027	-2.1189	43	0.3027	13.0161
330	61	389	2026-06-18 16:38:53.0911	SALIDA	-50	0	0	223	0	0
331	700	390	2026-06-18 16:38:53.0911	SALIDA	-2	3.28816	-6.57632	8	3.28816	26.30528
332	3	391	2026-06-18 16:38:53.0911	SALIDA	-12	0	0	52	0	0
333	862	392	2026-06-19 10:19:42.701687	SALIDA	-1	0	0	0	0	0
334	861	393	2026-06-19 10:19:42.701687	SALIDA	-1	0	0	0	0	0
335	80	394	2026-06-19 14:50:07.03026	SALIDA	-2	0	0	29	0	0
336	3	395	2026-06-19 15:51:08.768395	SALIDA	-4	0	0	48	0	0
337	62	396	2026-06-19 15:51:08.768395	SALIDA	-4	0	0	4	0	0
338	1005	397	2026-06-20 09:29:03.569753	ENTRADA	100	18.7288	1872.88	100	18.7288	1872.88
339	1006	398	2026-06-20 09:29:03.569753	ENTRADA	200	9.3644	1872.88	200	9.3644	1872.88
340	1006	399	2026-06-20 09:41:07.375905	SALIDA	-4	9.3644	-37.4576	196	9.3644	1835.4224
341	1005	400	2026-06-20 09:41:07.375905	SALIDA	-1	18.7288	-18.7288	99	18.7288	1854.1512
342	59	401	2026-06-20 12:52:36.185487	SALIDA	-1	3.3051	-3.3051	5	3.3051	16.5255
343	915	402	2026-06-22 16:17:54.92551	SALIDA	-1	3.6723	-3.6723	14	3.6723	51.4122
344	904	403	2026-06-22 16:17:54.92551	SALIDA	-1	25.4237	-25.4237	1	25.4237	25.4237
345	1000	404	2026-06-24 11:11:36.408911	SALIDA	-5	8.6864	-43.432	87	8.6864	755.7168
346	7	405	2026-06-24 12:04:01.552726	SALIDA	-1	0	0	3	0	0
347	49	406	2026-06-24 12:04:01.552726	SALIDA	-1	0	0	4	0	0
348	20	407	2026-06-24 12:04:01.552726	SALIDA	-1	0	0	84	0	0
349	1000	408	2026-06-24 12:04:01.552726	SALIDA	-5	8.6864	-43.432	82	8.6864	712.2848
350	1001	409	2026-06-24 12:04:01.552726	SALIDA	-2	0.8651	-1.7302	22	0.8651	19.0322
351	3	410	2026-06-24 12:04:01.552726	SALIDA	-2	0	0	46	0	0
352	8	411	2026-06-24 12:04:01.552726	SALIDA	-1	0	0	4	0	0
353	709	412	2026-06-24 12:04:01.552726	SALIDA	-1	0.8475	-0.8475	9	0.8475	7.6275
354	41	413	2026-06-24 12:04:01.552726	SALIDA	-1	0	0	1	0	0
355	46	414	2026-06-24 12:04:01.552726	SALIDA	-2	0	0	4	0	0
356	38	415	2026-06-24 12:04:01.552726	SALIDA	-1	0	0	4	0	0
357	8	416	2026-06-26 10:58:09.253166	SALIDA	-1	0	0	3	0	0
358	33	417	2026-06-26 10:58:09.253166	SALIDA	-1	0	0	10	0	0
359	1000	418	2026-06-26 10:58:09.253166	SALIDA	-1	8.6864	-8.6864	81	8.6864	703.5984
360	1002	419	2026-06-26 10:58:09.253166	SALIDA	-1	0.3027	-0.3027	42	0.3027	12.7134
361	1000	420	2026-06-26 15:32:02.41894	SALIDA	-2	8.6864	-17.3728	79	8.6864	686.2256
362	3	421	2026-06-26 15:32:02.41894	SALIDA	-2	0	0	44	0	0
363	61	422	2026-06-26 15:32:02.41894	SALIDA	-10	0	0	213	0	0
364	105	423	2026-06-26 16:48:27.790414	ENTRADA	1	0	0	1	0	0
365	105	424	2026-06-26 16:50:50.663761	SALIDA	-1	0	0	0	0	0
366	105	425	2026-06-30 15:50:48.233826	ENTRADA	1	0	0	1	0	0
367	60	426	2026-06-30 18:09:58.93312	SALIDA	-1	0	0	6	0	0
368	90	427	2026-07-01 09:26:40.910804	SALIDA	-4	0	0	12	0	0
369	1045	428	2026-07-01 11:32:12.245114	ENTRADA	8	0	0	8	0	0
370	114	429	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
371	203	430	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
372	204	431	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
373	206	432	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
374	205	433	2026-07-01 11:32:12.245114	ENTRADA	16	0	0	16	0	0
375	1043	434	2026-07-01 11:32:12.245114	ENTRADA	10	0	0	10	0	0
376	1044	435	2026-07-01 11:32:12.245114	ENTRADA	4	0	0	4	0	0
377	122	436	2026-07-01 11:32:12.245114	ENTRADA	8	0	0	8	0	0
378	123	437	2026-07-01 11:32:12.245114	ENTRADA	4	0	0	4	0	0
379	124	438	2026-07-01 11:32:12.245114	ENTRADA	4	0	0	4	0	0
380	125	439	2026-07-01 11:32:12.245114	ENTRADA	2	0	0	2	0	0
381	126	440	2026-07-01 11:32:12.245114	ENTRADA	4	0	0	4	0	0
382	127	441	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
383	128	442	2026-07-01 11:32:12.245114	ENTRADA	2	0	0	2	0	0
384	129	443	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
385	130	444	2026-07-01 11:32:12.245114	ENTRADA	3	0	0	3	0	0
386	131	445	2026-07-01 11:32:12.245114	ENTRADA	4	0	0	4	0	0
387	132	446	2026-07-01 11:32:12.245114	ENTRADA	3	0	0	3	0	0
388	133	447	2026-07-01 11:32:12.245114	ENTRADA	6	0	0	6	0	0
389	1035	448	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
390	1036	449	2026-07-01 11:32:12.245114	ENTRADA	3	0	0	3	0	0
391	1037	450	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
392	1038	451	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
393	207	452	2026-07-01 11:32:12.245114	ENTRADA	2	0	0	2	0	0
394	208	453	2026-07-01 11:32:12.245114	ENTRADA	2	0	0	2	0	0
395	209	454	2026-07-01 11:32:12.245114	ENTRADA	5	0	0	5	0	0
396	848	455	2026-07-01 11:32:12.245114	ENTRADA	2	0	0	2	0	0
397	1011	456	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
398	1012	457	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
399	1013	458	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
400	1014	459	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
401	1015	460	2026-07-01 11:32:12.245114	ENTRADA	3	0	0	3	0	0
402	1016	461	2026-07-01 11:32:12.245114	ENTRADA	6	0	0	6	0	0
403	1017	462	2026-07-01 11:32:12.245114	ENTRADA	4	0	0	4	0	0
404	1018	463	2026-07-01 11:32:12.245114	ENTRADA	2	0	0	2	0	0
405	1019	464	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
406	1020	465	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
407	1021	466	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
408	1022	467	2026-07-01 11:32:12.245114	ENTRADA	1	0	0	1	0	0
409	91	468	2026-07-01 11:40:53.661071	SALIDA	-1	0	0	1	0	0
410	733	469	2026-07-01 11:40:53.661071	SALIDA	-1	0	0	1	0	0
411	80	470	2026-07-01 11:40:53.661071	SALIDA	-2	0	0	27	0	0
412	905	471	2026-07-01 11:40:53.661071	SALIDA	-1	15.2542	-15.2542	7	15.2542	106.7794
413	96	472	2026-07-01 11:40:53.661071	SALIDA	-1	0	0	12	0	0
414	83	473	2026-07-01 11:40:53.661071	SALIDA	-1	0	0	6	0	0
415	903	474	2026-07-01 11:40:53.661071	SALIDA	-1	15.2542	-15.2542	5	15.2542	76.271
416	940	475	2026-07-01 11:40:53.661071	SALIDA	-1	15.2542	-15.2542	3	15.2542	45.7626
417	84	476	2026-07-01 11:40:53.661071	SALIDA	-1	14.124267	-14.124267	2	14.124267	28.248533
418	1045	477	2026-07-01 11:40:53.661071	SALIDA	-1	0	0	7	0	0
419	97	478	2026-07-01 11:40:53.661071	SALIDA	-2	0	0	7	0	0
420	58	479	2026-07-01 11:52:06.472716	SALIDA	-1	0	0	2	0	0
421	10	480	2026-07-01 11:52:06.472716	SALIDA	-1	0.9746	-0.9746	5	0.9746	4.873
422	16	481	2026-07-01 11:54:15.498982	SALIDA	-1	2.03392	-2.03392	4	2.03392	8.13568
423	1046	482	2026-07-01 14:26:09.155978	ENTRADA	1	3.3898	3.3898	1	3.3898	3.3898
424	1047	483	2026-07-01 14:46:00.982824	ENTRADA	1	18.6441	18.6441	1	18.6441	18.6441
425	1048	484	2026-07-01 14:54:48.335631	ENTRADA	1	12.7119	12.7119	1	12.7119	12.7119
426	1049	485	2026-07-01 14:54:48.335631	ENTRADA	1	1.2712	1.2712	1	1.2712	1.2712
427	1051	486	2026-07-01 15:11:13.817668	ENTRADA	1	23.7288	23.7288	1	23.7288	23.7288
428	1052	487	2026-07-01 15:11:13.817668	ENTRADA	2	7.2034	14.4068	2	7.2034	14.4068
429	1049	488	2026-07-01 15:11:13.817668	ENTRADA	1	1.2712	1.2712	2	1.2712	2.5424
430	1053	489	2026-07-01 15:11:13.817668	ENTRADA	2	1.6949	3.3898	2	1.6949	3.3898
431	1050	490	2026-07-01 15:11:13.817668	ENTRADA	1	4.2373	4.2373	1	4.2373	4.2373
432	1054	491	2026-07-02 09:25:25.786076	ENTRADA	1	15.2542	15.2542	1	15.2542	15.2542
433	1055	492	2026-07-02 09:38:47.417464	ENTRADA	1	7.6271	7.6271	1	7.6271	7.6271
434	1057	493	2026-07-02 09:38:47.417464	ENTRADA	1	16.5254	16.5254	1	16.5254	16.5254
435	1056	494	2026-07-02 09:38:47.417464	ENTRADA	1	14.4068	14.4068	1	14.4068	14.4068
436	1058	495	2026-07-02 09:38:47.417464	ENTRADA	1	5.0847	5.0847	1	5.0847	5.0847
437	1059	496	2026-07-02 09:38:47.417464	ENTRADA	1	2.1186	2.1186	1	2.1186	2.1186
438	1060	497	2026-07-02 09:38:47.417464	ENTRADA	1	5.0847	5.0847	1	5.0847	5.0847
439	1061	498	2026-07-02 09:56:51.619171	ENTRADA	1	63.5593	63.5593	1	63.5593	63.5593
440	1062	499	2026-07-02 09:56:51.619171	ENTRADA	1	16.9492	16.9492	1	16.9492	16.9492
441	1064	500	2026-07-02 10:17:17.408256	ENTRADA	1	10.1695	10.1695	1	10.1695	10.1695
442	1063	501	2026-07-02 10:17:17.408256	ENTRADA	1	2.3729	2.3729	1	2.3729	2.3729
443	1065	502	2026-07-02 10:28:09.629164	ENTRADA	1	127.1186	127.1186	1	127.1186	127.1186
444	1067	503	2026-07-02 10:41:13.990228	ENTRADA	1	15.2542	15.2542	1	15.2542	15.2542
445	1068	504	2026-07-02 10:41:13.990228	ENTRADA	1	1.6949	1.6949	1	1.6949	1.6949
446	1066	505	2026-07-02 10:47:58.756248	ENTRADA	1	1.6949	1.6949	1	1.6949	1.6949
447	1070	506	2026-07-02 10:57:10.291035	ENTRADA	1	18.6441	18.6441	1	18.6441	18.6441
448	1069	507	2026-07-02 10:57:10.291035	ENTRADA	1	5.9322	5.9322	1	5.9322	5.9322
449	1077	508	2026-07-02 13:13:42.418208	ENTRADA	1	18.6441	18.6441	1	18.6441	18.6441
450	1079	509	2026-07-02 13:19:37.658652	ENTRADA	1	19.0678	19.0678	1	19.0678	19.0678
451	1078	510	2026-07-02 13:19:37.658652	ENTRADA	3	8.4746	25.4238	3	8.4746	25.4238
452	1080	511	2026-07-02 13:19:37.658652	ENTRADA	1	11.0169	11.0169	1	11.0169	11.0169
453	1081	512	2026-07-02 13:19:37.658652	ENTRADA	1	74.5763	74.5763	1	74.5763	74.5763
454	1082	513	2026-07-02 13:19:37.658652	ENTRADA	1	63.5593	63.5593	1	63.5593	63.5593
455	1083	514	2026-07-02 13:19:37.658652	ENTRADA	5	14.4068	72.034	5	14.4068	72.034
456	1084	515	2026-07-02 13:19:37.658652	ENTRADA	12	1.6949	20.3388	12	1.6949	20.3388
457	1085	516	2026-07-02 13:19:37.658652	ENTRADA	2	12.7119	25.4238	2	12.7119	25.4238
458	1086	517	2026-07-02 13:19:37.658652	ENTRADA	1	8.4746	8.4746	1	8.4746	8.4746
459	1079	518	2026-07-02 13:19:37.658652	ENTRADA	1	19.0678	19.0678	2	19.0678	38.1356
460	1088	519	2026-07-02 13:19:37.658652	ENTRADA	2	12.7119	25.4238	2	12.7119	25.4238
461	1087	520	2026-07-02 13:19:37.658652	ENTRADA	2	12.7119	25.4238	2	12.7119	25.4238
462	1100	521	2026-07-03 10:27:44.194865	ENTRADA	29	0	0	29	0	0
463	1101	522	2026-07-03 10:27:44.194865	ENTRADA	23	0	0	23	0	0
464	1102	523	2026-07-03 10:27:44.194865	ENTRADA	4	0	0	4	0	0
465	1103	524	2026-07-03 10:27:44.194865	ENTRADA	7	0	0	7	0	0
466	1104	525	2026-07-03 10:27:44.194865	ENTRADA	15	0	0	15	0	0
467	1105	526	2026-07-03 10:27:44.194865	ENTRADA	18	0	0	18	0	0
468	1106	527	2026-07-03 10:27:44.194865	ENTRADA	17	0	0	17	0	0
469	1107	528	2026-07-03 10:27:44.194865	ENTRADA	41	0	0	41	0	0
470	1108	529	2026-07-03 10:27:44.194865	ENTRADA	1	0	0	1	0	0
471	1109	530	2026-07-03 10:27:44.194865	ENTRADA	4	0	0	4	0	0
472	1110	531	2026-07-03 10:27:44.194865	ENTRADA	12	0	0	12	0	0
473	1111	532	2026-07-03 10:27:44.194865	ENTRADA	18	0	0	18	0	0
474	1112	533	2026-07-03 10:27:44.194865	ENTRADA	2	0	0	2	0	0
475	1113	534	2026-07-03 10:27:44.194865	ENTRADA	11	0	0	11	0	0
476	1114	535	2026-07-03 10:27:44.194865	ENTRADA	8	0	0	8	0	0
477	1115	536	2026-07-03 10:27:44.194865	ENTRADA	25	0	0	25	0	0
478	1116	537	2026-07-03 10:27:44.194865	ENTRADA	12	0	0	12	0	0
479	1117	538	2026-07-03 10:27:44.194865	ENTRADA	21	0	0	21	0	0
480	1118	539	2026-07-03 10:27:44.194865	ENTRADA	4	0	0	4	0	0
481	1119	540	2026-07-03 10:27:44.194865	ENTRADA	8	0	0	8	0	0
482	1120	541	2026-07-03 10:27:44.194865	ENTRADA	23	0	0	23	0	0
483	1121	542	2026-07-03 10:27:44.194865	ENTRADA	1	0	0	1	0	0
484	1122	543	2026-07-03 10:27:44.194865	ENTRADA	2	0	0	2	0	0
485	1123	544	2026-07-03 10:27:44.194865	ENTRADA	14	0	0	14	0	0
486	1124	545	2026-07-03 10:27:44.194865	ENTRADA	1	0	0	1	0	0
487	1125	546	2026-07-03 10:27:44.194865	ENTRADA	2	0	0	2	0	0
488	1126	547	2026-07-03 10:27:44.194865	ENTRADA	2	0	0	2	0	0
489	1127	548	2026-07-03 10:27:44.194865	ENTRADA	11	0	0	11	0	0
490	1128	549	2026-07-03 10:27:44.194865	ENTRADA	1	0	0	1	0	0
491	1129	550	2026-07-03 10:27:44.194865	ENTRADA	1	0	0	1	0	0
492	1130	551	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
493	1131	552	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
494	1132	553	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
495	1133	554	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
496	1134	555	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
497	1135	556	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
498	1136	557	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
499	1137	558	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
500	1138	559	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
501	1139	560	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
502	1140	561	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
503	1141	562	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
504	1142	563	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
505	1143	564	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
506	1144	565	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
507	1145	566	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
508	1146	567	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
509	1147	568	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
510	1148	569	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
511	1149	570	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
512	1150	571	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
513	1151	572	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
514	1152	573	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
515	1153	574	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
516	1154	575	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
517	1155	576	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
518	1156	577	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
519	1157	578	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
520	1158	579	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
521	1159	580	2026-07-03 10:34:51.389806	ENTRADA	1	0	0	1	0	0
522	1160	581	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
523	1161	582	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
524	1162	583	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
525	1163	584	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
526	1164	585	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
527	1165	586	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
528	1166	587	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
529	1167	588	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
530	1168	589	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
531	1169	590	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
532	1170	591	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
533	1171	592	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
534	1172	593	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
535	1173	594	2026-07-03 10:46:05.341094	ENTRADA	7	0	0	7	0	0
536	1174	595	2026-07-03 10:46:05.341094	ENTRADA	2	0	0	2	0	0
537	1175	596	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
538	1176	597	2026-07-03 10:46:05.341094	ENTRADA	177	0	0	177	0	0
539	1177	598	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
540	1178	599	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
541	1179	600	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
542	1180	601	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
543	1181	602	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
544	1182	603	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
545	1183	604	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
546	1184	605	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
547	1185	606	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
548	1281	607	2026-07-03 10:46:05.341094	ENTRADA	2	0	0	2	0	0
549	1187	608	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
550	1188	609	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
551	1189	610	2026-07-03 10:46:05.341094	ENTRADA	1	0	0	1	0	0
552	1190	611	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
553	1191	612	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
554	1192	613	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
555	1194	614	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
556	1195	615	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
557	1196	616	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
558	1197	617	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
559	1199	618	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
560	1200	619	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
561	1201	620	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
562	1202	621	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
563	1203	622	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
564	1204	623	2026-07-03 10:55:49.956572	ENTRADA	2	0	0	2	0	0
565	1205	624	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
566	1206	625	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
567	1207	626	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
568	1208	627	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
569	1209	628	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
570	1210	629	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
571	1211	630	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
572	1212	631	2026-07-03 10:55:49.956572	ENTRADA	2	0	0	2	0	0
573	1213	632	2026-07-03 10:55:49.956572	ENTRADA	2	0	0	2	0	0
574	1214	633	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
575	1215	634	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
576	1216	635	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
577	1217	636	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
578	1218	637	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
579	1219	638	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
580	1220	639	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
581	1221	640	2026-07-03 10:55:49.956572	ENTRADA	1	0	0	1	0	0
582	1222	641	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
583	1223	642	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
584	1224	643	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
585	1225	644	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
586	1226	645	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
587	1227	646	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
588	1228	647	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
589	1229	648	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
590	1230	649	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
591	1231	650	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
592	1232	651	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
593	1233	652	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
594	1234	653	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
595	1235	654	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
596	1236	655	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
597	1237	656	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
598	1238	657	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
599	1239	658	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
600	1240	659	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
601	1241	660	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
602	1242	661	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
603	1243	662	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
604	1244	663	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
605	1245	664	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
606	1246	665	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
607	1247	666	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
608	1248	667	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
609	1249	668	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
610	1251	669	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
611	1252	670	2026-07-03 11:03:18.481862	ENTRADA	1	0	0	1	0	0
612	1253	671	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
613	1254	672	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
614	1255	673	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
615	1256	674	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
616	1257	675	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
617	1258	676	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
618	1259	677	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
619	1260	678	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
620	1261	679	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
621	1262	680	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
622	1263	681	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
623	1264	682	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
624	1265	683	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
625	1266	684	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
626	1267	685	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
627	1268	686	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
628	1269	687	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
629	1270	688	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
630	1271	689	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
631	1272	690	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
632	1273	691	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
633	1274	692	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
634	1275	693	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
635	1276	694	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
636	1277	695	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
637	1278	696	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
638	1279	697	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
639	1280	698	2026-07-03 11:20:21.96392	ENTRADA	1	0	0	1	0	0
640	1282	699	2026-07-03 11:20:21.96392	ENTRADA	22	0	0	22	0	0
641	1283	700	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
642	1284	701	2026-07-03 11:31:21.37007	ENTRADA	3	0	0	3	0	0
643	1285	702	2026-07-03 11:31:21.37007	ENTRADA	2	0	0	2	0	0
644	1286	703	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
645	1287	704	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
646	1288	705	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
647	1289	706	2026-07-03 11:31:21.37007	ENTRADA	2	0	0	2	0	0
648	1290	707	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
649	1291	708	2026-07-03 11:31:21.37007	ENTRADA	2	0	0	2	0	0
650	1292	709	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
651	1293	710	2026-07-03 11:31:21.37007	ENTRADA	4	0	0	4	0	0
652	1294	711	2026-07-03 11:31:21.37007	ENTRADA	4	0	0	4	0	0
653	1295	712	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
654	1296	713	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
655	1297	714	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
656	1298	715	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
657	1299	716	2026-07-03 11:31:21.37007	ENTRADA	3	0	0	3	0	0
658	1300	717	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
659	1301	718	2026-07-03 11:31:21.37007	ENTRADA	2	0	0	2	0	0
660	1302	719	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
661	1303	720	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
662	1304	721	2026-07-03 11:31:21.37007	ENTRADA	40	0	0	40	0	0
663	1305	722	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
664	1306	723	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
665	1307	724	2026-07-03 11:31:21.37007	ENTRADA	2	0	0	2	0	0
666	1308	725	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
667	1309	726	2026-07-03 11:31:21.37007	ENTRADA	2	0	0	2	0	0
668	1310	727	2026-07-03 11:31:21.37007	ENTRADA	3	0	0	3	0	0
669	1311	728	2026-07-03 11:31:21.37007	ENTRADA	6	0	0	6	0	0
670	1312	729	2026-07-03 11:31:21.37007	ENTRADA	1	0	0	1	0	0
671	1313	730	2026-07-03 11:31:21.37007	ENTRADA	2	0	0	2	0	0
672	1314	731	2026-07-03 11:31:21.37007	ENTRADA	7	0	0	7	0	0
673	1315	732	2026-07-03 11:31:21.37007	ENTRADA	90	0	0	90	0	0
674	1316	733	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
675	1319	734	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
676	1320	735	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
677	1321	736	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
678	1322	737	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
679	1323	738	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
680	1324	739	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
681	1325	740	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
682	1326	741	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
683	1327	742	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
684	1328	743	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
685	1329	744	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
686	1330	745	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
687	1331	746	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
688	1332	747	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
689	1333	748	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
690	1334	749	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
691	1335	750	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
692	1336	751	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
693	1337	752	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
694	1338	753	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
695	1339	754	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
696	1340	755	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
697	1341	756	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
698	1342	757	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
699	1317	758	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
700	1318	759	2026-07-03 11:41:32.82707	ENTRADA	1	0	0	1	0	0
701	1343	760	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
702	1344	761	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
703	1345	762	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
704	1346	763	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
705	1347	764	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
706	1348	765	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
707	1349	766	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
708	1350	767	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
709	1351	768	2026-07-03 11:45:46.25708	ENTRADA	14	0	0	14	0	0
710	1352	769	2026-07-03 11:45:46.25708	ENTRADA	4	0	0	4	0	0
711	1353	770	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
712	1354	771	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
713	1355	772	2026-07-03 11:45:46.25708	ENTRADA	1	0	0	1	0	0
714	1356	773	2026-07-03 11:45:46.25708	ENTRADA	0.5	0	0	0.5	0	0
715	1357	774	2026-07-03 11:45:46.25708	ENTRADA	2	0	0	2	0	0
716	1358	775	2026-07-03 11:45:46.25708	ENTRADA	12	0	0	12	0	0
717	1359	776	2026-07-03 11:45:46.25708	ENTRADA	50	0	0	50	0	0
718	1389	777	2026-07-03 14:42:01.120608	ENTRADA	3	295.7627	887.2881	3	295.7627	887.2881
719	1390	778	2026-07-03 14:42:01.120608	ENTRADA	3	59.1949	177.5847	3	59.1949	177.5847
720	1391	779	2026-07-03 14:42:01.120608	ENTRADA	3	253.8347	761.5041	3	253.8347	761.5041
721	1392	780	2026-07-03 14:42:01.120608	ENTRADA	115	74.1525	8527.537	115	74.1525	8527.537
722	1393	781	2026-07-03 14:42:01.120608	ENTRADA	8.58	141.5297	1214.3248	8.58	141.5297	1214.3248
723	1394	782	2026-07-03 14:42:01.120608	ENTRADA	1	8.3898	8.3898	1	8.3898	8.3898
724	1395	783	2026-07-03 14:42:01.120608	ENTRADA	3	338.9025	1016.7075	3	338.9025	1016.7075
725	1396	784	2026-07-03 14:42:01.120608	ENTRADA	18	109.322	1967.796	18	109.322	1967.796
726	1397	785	2026-07-03 14:42:01.120608	ENTRADA	7	8.378	58.646	7	8.378	58.646
727	1398	786	2026-07-03 14:42:01.120608	ENTRADA	3	185.5932	556.7796	3	185.5932	556.7796
728	1399	787	2026-07-03 14:51:29.57401	ENTRADA	24	135.6017	3254.441	24	135.6017	3254.441
729	1400	788	2026-07-03 15:00:13.214196	ENTRADA	12	40.1695	482.034	12	40.1695	482.034
730	1401	789	2026-07-03 15:00:13.214196	ENTRADA	6	9.1102	54.6612	6	9.1102	54.6612
731	1402	790	2026-07-03 15:00:13.214196	ENTRADA	1	16.0169	16.0169	1	16.0169	16.0169
732	1403	791	2026-07-03 15:00:13.214196	ENTRADA	4	376.2712	1505.0848	4	376.2712	1505.0848
733	1404	792	2026-07-03 15:00:13.214196	ENTRADA	3	37.2034	111.6102	3	37.2034	111.6102
734	1405	793	2026-07-03 15:00:13.214196	ENTRADA	2	77.9661	155.9322	2	77.9661	155.9322
735	1406	794	2026-07-03 15:00:13.214196	ENTRADA	10	2.1186	21.186	10	2.1186	21.186
736	1407	795	2026-07-03 15:00:13.214196	ENTRADA	3	16.0169	48.0507	3	16.0169	48.0507
737	1408	796	2026-07-03 15:00:13.214196	ENTRADA	2	31.3559	62.7118	2	31.3559	62.7118
738	1409	797	2026-07-03 15:00:13.214196	ENTRADA	2	4.1525	8.305	2	4.1525	8.305
739	1046	798	2026-07-03 15:38:05.590967	SALIDA	-1	3.3898	-3.3898	0	3.3898	0
740	1047	799	2026-07-03 15:39:37.451765	SALIDA	-1	18.6441	-18.6441	0	18.6441	0
741	1061	800	2026-07-03 15:47:00.607626	SALIDA	-1	63.5593	-63.5593	0	63.5593	0
742	1054	801	2026-07-03 15:47:00.607626	SALIDA	-1	15.2542	-15.2542	0	15.2542	0
743	1062	802	2026-07-03 15:47:00.607626	SALIDA	-1	16.9492	-16.9492	0	16.9492	0
744	1067	803	2026-07-03 15:49:37.301857	SALIDA	-1	15.2542	-15.2542	0	15.2542	0
745	1068	804	2026-07-03 15:49:37.301857	SALIDA	-1	1.6949	-1.6949	0	1.6949	0
746	1066	805	2026-07-03 15:49:37.301857	SALIDA	-1	1.6949	-1.6949	0	1.6949	0
747	1065	806	2026-07-03 15:54:58.01452	SALIDA	-1	127.1186	-127.1186	0	127.1186	0
748	1048	807	2026-07-03 16:00:59.328755	SALIDA	-1	12.7119	-12.7119	0	12.7119	0
749	1049	808	2026-07-03 16:00:59.328755	SALIDA	-2	1.2712	-2.5424	0	1.2712	0
750	1055	809	2026-07-03 16:00:59.328755	SALIDA	-1	7.6271	-7.6271	0	7.6271	0
751	1057	810	2026-07-03 16:00:59.328755	SALIDA	-1	16.5254	-16.5254	0	16.5254	0
752	1056	811	2026-07-03 16:00:59.328755	SALIDA	-1	14.4068	-14.4068	0	14.4068	0
753	1058	812	2026-07-03 16:00:59.328755	SALIDA	-1	5.0847	-5.0847	0	5.0847	0
754	1059	813	2026-07-03 16:00:59.328755	SALIDA	-1	2.1186	-2.1186	0	2.1186	0
755	1060	814	2026-07-03 16:00:59.328755	SALIDA	-1	5.0847	-5.0847	0	5.0847	0
756	1064	815	2026-07-03 16:07:05.85984	SALIDA	-1	10.1695	-10.1695	0	10.1695	0
757	1063	816	2026-07-03 16:07:05.85984	SALIDA	-1	2.3729	-2.3729	0	2.3729	0
758	1070	817	2026-07-03 16:07:05.85984	SALIDA	-1	18.6441	-18.6441	0	18.6441	0
759	1069	818	2026-07-03 16:07:05.85984	SALIDA	-1	5.9322	-5.9322	0	5.9322	0
760	1051	819	2026-07-03 16:13:27.729641	SALIDA	-1	23.7288	-23.7288	0	23.7288	0
761	1052	820	2026-07-03 16:13:27.729641	SALIDA	-2	7.2034	-14.4068	0	7.2034	0
762	1053	821	2026-07-03 16:13:27.729641	SALIDA	-2	1.6949	-3.3898	0	1.6949	0
763	1050	822	2026-07-03 16:13:27.729641	SALIDA	-1	4.2373	-4.2373	0	4.2373	0
764	1077	823	2026-07-03 16:48:55.752729	SALIDA	-1	18.6441	-18.6441	0	18.6441	0
765	1287	824	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
766	1079	825	2026-07-03 16:48:55.752729	SALIDA	-2	19.0678	-38.1356	0	19.0678	0
767	1078	826	2026-07-03 16:48:55.752729	SALIDA	-3	8.4746	-25.4238	0	8.4746	0
768	1080	827	2026-07-03 16:48:55.752729	SALIDA	-1	11.0169	-11.0169	0	11.0169	0
769	1081	828	2026-07-03 16:48:55.752729	SALIDA	-1	74.5763	-74.5763	0	74.5763	0
770	1082	829	2026-07-03 16:48:55.752729	SALIDA	-1	63.5593	-63.5593	0	63.5593	0
771	1083	830	2026-07-03 16:48:55.752729	SALIDA	-5	14.4068	-72.034	0	14.4068	0
772	1084	831	2026-07-03 16:48:55.752729	SALIDA	-12	1.6949	-20.3388	0	1.6949	0
773	1085	832	2026-07-03 16:48:55.752729	SALIDA	-2	12.7119	-25.4238	0	12.7119	0
774	1086	833	2026-07-03 16:48:55.752729	SALIDA	-1	8.4746	-8.4746	0	8.4746	0
775	1088	834	2026-07-03 16:48:55.752729	SALIDA	-2	12.7119	-25.4238	0	12.7119	0
776	1087	835	2026-07-03 16:48:55.752729	SALIDA	-2	12.7119	-25.4238	0	12.7119	0
777	1389	836	2026-07-03 16:48:55.752729	SALIDA	-3	295.7627	-887.2881	0	295.7627	0
778	1390	837	2026-07-03 16:48:55.752729	SALIDA	-3	59.1949	-177.5847	0	59.1949	0
779	1391	838	2026-07-03 16:48:55.752729	SALIDA	-3	253.8347	-761.5041	0	253.8347	0
780	1392	839	2026-07-03 16:48:55.752729	SALIDA	-115	74.1525	-8527.537	0	74.1525	0
781	1393	840	2026-07-03 16:48:55.752729	SALIDA	-8.58	141.5297	-1214.3248	0	141.5297	0
782	1394	841	2026-07-03 16:48:55.752729	SALIDA	-1	8.3898	-8.3898	0	8.3898	0
783	1395	842	2026-07-03 16:48:55.752729	SALIDA	-3	338.9025	-1016.7075	0	338.9025	0
784	1396	843	2026-07-03 16:48:55.752729	SALIDA	-18	109.322	-1967.796	0	109.322	0
785	1397	844	2026-07-03 16:48:55.752729	SALIDA	-7	8.378	-58.646	0	8.378	0
786	1398	845	2026-07-03 16:48:55.752729	SALIDA	-3	185.5932	-556.7796	0	185.5932	0
787	1399	846	2026-07-03 16:48:55.752729	SALIDA	-24	135.6017	-3254.441	0	135.6017	0
788	1400	847	2026-07-03 16:48:55.752729	SALIDA	-12	40.1695	-482.034	0	40.1695	0
789	1401	848	2026-07-03 16:48:55.752729	SALIDA	-6	9.1102	-54.6612	0	9.1102	0
790	1402	849	2026-07-03 16:48:55.752729	SALIDA	-1	16.0169	-16.0169	0	16.0169	0
791	1403	850	2026-07-03 16:48:55.752729	SALIDA	-4	376.2712	-1505.0848	0	376.2712	0
792	1404	851	2026-07-03 16:48:55.752729	SALIDA	-3	37.2034	-111.6102	0	37.2034	0
793	1405	852	2026-07-03 16:48:55.752729	SALIDA	-2	77.9661	-155.9322	0	77.9661	0
794	1406	853	2026-07-03 16:48:55.752729	SALIDA	-10	2.1186	-21.186	0	2.1186	0
795	1407	854	2026-07-03 16:48:55.752729	SALIDA	-3	16.0169	-48.0507	0	16.0169	0
796	1408	855	2026-07-03 16:48:55.752729	SALIDA	-2	31.3559	-62.7118	0	31.3559	0
797	1409	856	2026-07-03 16:48:55.752729	SALIDA	-2	4.1525	-8.305	0	4.1525	0
798	734	857	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	5	0	0
799	1159	858	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
800	1350	859	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
801	1349	860	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
802	1348	861	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
803	1347	862	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
804	1319	863	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
805	1225	864	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
806	1346	865	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
807	1359	866	2026-07-03 16:48:55.752729	SALIDA	-50	0	0	0	0	0
808	1334	867	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
809	1340	868	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
810	1329	869	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
811	1206	870	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
812	1158	871	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
813	1343	872	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
814	1254	873	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
815	1344	874	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
816	1345	875	2026-07-03 16:48:55.752729	SALIDA	-1	0	0	0	0	0
817	1098	876	2026-07-03 17:03:40.296913	ENTRADA	1	88.1356	88.1356	1	88.1356	88.1356
818	1094	877	2026-07-03 17:03:40.296913	ENTRADA	1	88.1356	88.1356	1	88.1356	88.1356
819	1095	878	2026-07-03 17:03:40.296913	ENTRADA	1.5	29.378	44.067	1.5	29.378	44.067
820	1072	879	2026-07-03 17:03:40.296913	ENTRADA	2	6.7797	13.5594	2	6.7797	13.5594
821	1073	880	2026-07-03 17:03:40.296913	ENTRADA	6	1.2712	7.6272	6	1.2712	7.6272
822	1089	881	2026-07-03 17:03:40.296913	ENTRADA	4	3.3898	13.5592	4	3.3898	13.5592
823	1090	882	2026-07-03 17:03:40.296913	ENTRADA	10	1.6949	16.949	10	1.6949	16.949
824	1099	883	2026-07-03 17:03:40.296913	ENTRADA	2	25.4237	50.8474	2	25.4237	50.8474
825	1096	884	2026-07-03 17:03:40.296913	ENTRADA	2	15.2542	30.5084	2	15.2542	30.5084
826	1097	885	2026-07-03 17:03:40.296913	ENTRADA	2	38.1356	76.2712	2	38.1356	76.2712
827	1091	886	2026-07-03 17:03:40.296913	ENTRADA	1	6.7797	6.7797	1	6.7797	6.7797
828	1092	887	2026-07-03 17:03:40.296913	ENTRADA	2	3.3898	6.7796	2	3.3898	6.7796
829	1074	888	2026-07-03 17:03:40.296913	ENTRADA	3	1.2712	3.8136	3	1.2712	3.8136
830	1075	889	2026-07-03 17:03:40.296913	ENTRADA	5	1.2712	6.356	5	1.2712	6.356
831	1076	890	2026-07-03 17:03:40.296913	ENTRADA	1	8.4746	8.4746	1	8.4746	8.4746
832	1093	891	2026-07-03 17:03:40.296913	ENTRADA	1	27.1186	27.1186	1	27.1186	27.1186
833	1071	892	2026-07-03 17:03:40.296913	ENTRADA	3	33.8983	101.6949	3	33.8983	101.6949
834	1098	893	2026-07-03 17:11:03.753714	SALIDA	-1	88.1356	-88.1356	0	88.1356	0
835	1094	894	2026-07-03 17:11:03.753714	SALIDA	-1	88.1356	-88.1356	0	88.1356	0
836	1095	895	2026-07-03 17:11:03.753714	SALIDA	-1.5	29.378	-44.067	0	29.378	0
837	1072	896	2026-07-03 17:11:03.753714	SALIDA	-2	6.7797	-13.5594	0	6.7797	0
838	1073	897	2026-07-03 17:11:03.753714	SALIDA	-6	1.2712	-7.6272	0	1.2712	0
839	1089	898	2026-07-03 17:11:03.753714	SALIDA	-4	3.3898	-13.5592	0	3.3898	0
840	1090	899	2026-07-03 17:11:03.753714	SALIDA	-10	1.6949	-16.949	0	1.6949	0
841	1099	900	2026-07-03 17:11:03.753714	SALIDA	-2	25.4237	-50.8474	0	25.4237	0
842	1096	901	2026-07-03 17:11:03.753714	SALIDA	-2	15.2542	-30.5084	0	15.2542	0
843	1097	902	2026-07-03 17:11:03.753714	SALIDA	-2	38.1356	-76.2712	0	38.1356	0
844	1091	903	2026-07-03 17:11:03.753714	SALIDA	-1	6.7797	-6.7797	0	6.7797	0
845	1092	904	2026-07-03 17:11:03.753714	SALIDA	-2	3.3898	-6.7796	0	3.3898	0
846	1074	905	2026-07-03 17:11:03.753714	SALIDA	-3	1.2712	-3.8136	0	1.2712	0
847	1075	906	2026-07-03 17:11:03.753714	SALIDA	-5	1.2712	-6.356	0	1.2712	0
848	1076	907	2026-07-03 17:11:03.753714	SALIDA	-1	8.4746	-8.4746	0	8.4746	0
849	1093	908	2026-07-03 17:11:03.753714	SALIDA	-1	27.1186	-27.1186	0	27.1186	0
850	1071	909	2026-07-03 17:11:03.753714	SALIDA	-3	33.8983	-101.6949	0	33.8983	0
851	1104	910	2026-07-03 17:11:03.753714	SALIDA	-2	0	0	13	0	0
852	872	911	2026-07-04 09:26:19.589764	SALIDA	-1	0	0	0	0	0
853	58	912	2026-07-04 10:50:33.434221	SALIDA	-1	0	0	1	0	0
854	55	913	2026-07-04 10:50:33.434221	SALIDA	-2	0	0	0	0	0
855	1186	914	2026-07-04 10:52:32.534058	ENTRADA	1	0	0	1	0	0
856	1250	915	2026-07-04 10:52:32.534058	ENTRADA	1	0	0	1	0	0
857	3	916	2026-07-08 11:54:52.7645	SALIDA	-4	0	0	40	0	0
858	705	917	2026-07-08 11:54:52.7645	SALIDA	-2	3.3051	-6.6102	6	3.3051	19.8306
859	703	918	2026-07-08 11:54:52.7645	SALIDA	-2	3.3051	-6.6102	6	3.3051	19.8306
860	1000	919	2026-07-08 11:54:52.7645	SALIDA	-10	8.6864	-86.864	69	8.6864	599.3616
861	1414	920	2026-07-08 14:24:56.513157	ENTRADA	39	0	0	39	0	0
862	1413	921	2026-07-08 14:24:56.513157	ENTRADA	2	0	0	2	0	0
863	1414	922	2026-07-08 14:31:23.949436	ENTRADA	2	2.9661	5.9322	41	0.1446878	5.9322
864	1412	923	2026-07-08 14:31:23.949436	ENTRADA	1	11.0169	11.0169	1	11.0169	11.0169
865	1411	924	2026-07-08 14:31:23.949436	ENTRADA	1	12.7119	12.7119	1	12.7119	12.7119
866	1414	925	2026-07-08 14:41:49.022042	SALIDA	-40	0.1446878	-5.787512	1	0.1446878	0.1446878
867	1413	926	2026-07-08 14:41:49.022042	SALIDA	-2	0	0	0	0	0
868	1412	927	2026-07-08 14:41:49.022042	SALIDA	-1	11.0169	-11.0169	0	11.0169	0
869	1411	928	2026-07-08 14:41:49.022042	SALIDA	-1	12.7119	-12.7119	0	12.7119	0
870	978	929	2026-07-08 16:48:44.916612	SALIDA	-1	0	0	0	0	0
871	962	930	2026-07-08 17:20:22.740254	SALIDA	-1	0	0	0	0	0
872	984	931	2026-07-08 17:20:22.740254	SALIDA	-1	0	0	0	0	0
873	707	932	2026-07-08 17:25:51.630641	SALIDA	-1	0	0	2	0	0
874	976	933	2026-07-08 17:49:51.297195	SALIDA	-1	0	0	0	0	0
875	1212	934	2026-07-08 17:49:51.297195	SALIDA	-1	0	0	1	0	0
876	1419	935	2026-07-10 10:05:16.417177	ENTRADA	4	25.4237	101.6948	4	25.4237	101.6948
877	1416	936	2026-07-10 10:09:05.644842	ENTRADA	7	7.4576	52.2032	7	7.4576	52.2032
878	1416	937	2026-07-10 10:11:07.445334	ENTRADA	2	7.8814	15.7628	9	7.551778	67.966
879	1417	938	2026-07-10 10:24:19.615017	ENTRADA	25	0.3898	9.745	25	0.3898	9.745
880	1418	939	2026-07-10 10:24:19.615017	ENTRADA	1	3.4746	3.4746	1	3.4746	3.4746
881	1415	940	2026-07-10 10:25:57.156469	ENTRADA	20	0.8475	16.95	20	0.8475	16.95
882	1410	941	2026-07-10 10:27:39.019787	ENTRADA	1	266.9492	266.9492	1	266.9492	266.9492
883	1420	942	2026-07-10 11:37:53.056164	ENTRADA	28	34.7458	972.8824	28	34.7458	972.8824
884	1420	943	2026-07-10 12:10:53.14365	SALIDA	-28	34.7458	-972.8824	0	34.7458	0
885	1410	944	2026-07-10 12:22:22.656834	SALIDA	-1	266.9492	-266.9492	0	266.9492	0
886	1416	945	2026-07-10 12:27:07.170637	SALIDA	-9	7.551778	-67.966	0	7.551778	0
887	1417	946	2026-07-10 12:29:49.596766	SALIDA	-15	0.3898	-5.847	10	0.3898	3.898
888	1418	947	2026-07-10 12:29:49.596766	SALIDA	-1	3.4746	-3.4746	0	3.4746	0
889	3	948	2026-07-10 12:34:22.632213	SALIDA	-3	0	0	37	0	0
890	50	949	2026-07-10 12:34:22.632213	SALIDA	-1	0	0	102	0	0
891	1001	950	2026-07-10 12:34:22.632213	SALIDA	-2	0.8651	-1.7302	20	0.8651	17.302
892	9	951	2026-07-10 12:34:22.632213	SALIDA	-1	0	0	8	0	0
893	90	952	2026-07-10 12:35:59.587393	SALIDA	-4	0	0	8	0	0
894	1415	953	2026-07-10 12:56:23.356868	SALIDA	-20	0.8475	-16.95	0	0.8475	0
895	1419	954	2026-07-10 12:58:26.425952	SALIDA	-4	25.4237	-101.6948	0	25.4237	0
896	1411	955	2026-07-13 10:29:53.605484	ENTRADA	1	0	0	1	0	0
897	1412	956	2026-07-13 10:29:53.605484	ENTRADA	0.75	0	0	0.75	0	0
898	1000	957	2026-07-13 11:49:41.999068	SALIDA	-5	8.6864	-43.432	64	8.6864	555.9296
899	1421	958	2026-07-13 17:09:51.670357	ENTRADA	1	5.5085	5.5085	1	5.5085	5.5085
900	1421	959	2026-07-13 17:12:06.660939	SALIDA	-1	5.5085	-5.5085	0	5.5085	0
901	1005	960	2026-07-14 09:31:02.770507	SALIDA	-10	18.7288	-187.288	89	18.7288	1666.8632
902	1006	961	2026-07-14 09:31:02.770507	SALIDA	-20	9.3644	-187.288	176	9.3644	1648.1344
903	1422	962	2026-07-16 11:04:43.20636	ENTRADA	1	0	0	1	0	0
904	1413	963	2026-07-16 11:04:43.20636	ENTRADA	1	0	0	1	0	0
905	1414	964	2026-07-16 11:04:43.20636	ENTRADA	39	0	0	40	0.003617195	0.1446878
906	1424	965	2026-07-16 13:10:17.251367	ENTRADA	4	14.8093	59.2372	4	14.8093	59.2372
907	1423	966	2026-07-16 13:10:17.251367	ENTRADA	8	2.9551	23.6408	8	2.9551	23.6408
908	1423	967	2026-07-16 13:18:05.31164	SALIDA	-6	2.9551	-17.7306	2	2.9551	5.9102
909	700	968	2026-07-17 17:50:44.609762	SALIDA	-1	3.28816	-3.28816	7	3.28816	23.01712
910	1000	969	2026-07-17 17:50:44.609762	SALIDA	-2	8.6864	-17.3728	62	8.6864	538.5568
911	10	970	2026-07-17 17:50:44.609762	SALIDA	-1	0.9746	-0.9746	4	0.9746	3.8984
912	1425	971	2026-07-18 10:40:07.230411	ENTRADA	1	279.661	279.661	1	279.661	279.661
913	1425	972	2026-07-18 10:48:10.87587	SALIDA	-1	279.661	-279.661	0	279.661	0
914	1426	973	2026-07-18 12:33:13.687524	ENTRADA	1	42.3729	42.3729	1	42.3729	42.3729
915	1426	974	2026-07-18 12:42:37.540618	SALIDA	-1	42.3729	-42.3729	0	42.3729	0
916	1459	975	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
917	1458	976	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
918	1457	977	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
919	1456	978	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
920	1455	979	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
921	1454	980	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
922	1453	981	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
923	1452	982	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
924	1451	983	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
925	4	984	2026-07-20 09:39:51.585902	ENTRADA	50	0	0	263	0	0
926	7	985	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	4	0	0
927	20	986	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	85	0	0
928	45	987	2026-07-20 09:39:51.585902	ENTRADA	10	0	0	39	0	0
929	1003	988	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	73	3.6425097	265.9032
930	77	989	2026-07-20 09:39:51.585902	ENTRADA	3	0	0	3	0	0
931	1430	990	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
932	1431	991	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
933	1432	992	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
934	1433	993	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
935	1434	994	2026-07-20 09:39:51.585902	ENTRADA	2	0	0	2	0	0
936	1435	995	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
937	1436	996	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
938	1437	997	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
939	1438	998	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
940	1439	999	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
941	1440	1000	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
942	1441	1001	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
943	1442	1002	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
944	1443	1003	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
945	1444	1004	2026-07-20 09:39:51.585902	ENTRADA	2	0	0	2	0	0
946	1445	1005	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
947	1446	1006	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
948	1447	1007	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
949	1448	1008	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
950	83	1009	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	7	0	0
951	85	1010	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	13	3.3246462	43.2204
952	87	1011	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	10	11.389839	113.89839
953	1427	1012	2026-07-20 09:39:51.585902	ENTRADA	3	0	0	3	0	0
954	1428	1013	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
955	1429	1014	2026-07-20 09:39:51.585902	ENTRADA	1	0	0	1	0	0
956	734	1015	2026-07-20 18:00:26.862294	ENTRADA	1	0	0	6	0	0
957	733	1016	2026-07-20 18:00:26.862294	ENTRADA	1	0	0	2	0	0
958	1462	1017	2026-07-20 18:00:26.862294	ENTRADA	1	0	0	1	0	0
959	1461	1018	2026-07-20 18:00:26.862294	ENTRADA	1	0	0	1	0	0
960	1460	1019	2026-07-20 18:00:26.862294	ENTRADA	1	0	0	1	0	0
961	1470	1020	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
962	1464	1021	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
963	1471	1022	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
964	1012	1023	2026-07-21 12:45:31.700606	ENTRADA	2	0	0	3	0	0
965	1465	1024	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
966	1472	1025	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
967	1473	1026	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
968	1474	1027	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
969	1475	1028	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
970	1476	1029	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
971	1477	1030	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
972	1478	1031	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
973	1479	1032	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
974	1466	1033	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
975	1485	1034	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
976	1486	1035	2026-07-21 12:45:31.700606	ENTRADA	2	0	0	2	0	0
977	1480	1036	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
978	1481	1037	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
979	1482	1038	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
980	1483	1039	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
981	1484	1040	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
982	1487	1041	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
983	1488	1042	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
984	1489	1043	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
985	1490	1044	2026-07-21 12:45:31.700606	ENTRADA	6	0	0	6	0	0
986	1467	1045	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
987	1468	1046	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
988	1463	1047	2026-07-21 12:45:31.700606	ENTRADA	0.5	0	0	0.5	0	0
989	1469	1048	2026-07-21 12:45:31.700606	ENTRADA	1	0	0	1	0	0
990	1498	1049	2026-07-22 11:03:13.503617	ENTRADA	2	0	0	2	0	0
991	1497	1050	2026-07-22 11:03:13.503617	ENTRADA	6	0	0	6	0	0
992	1496	1051	2026-07-22 11:03:13.503617	ENTRADA	1	0	0	1	0	0
993	1495	1052	2026-07-22 11:03:13.503617	ENTRADA	5	0	0	5	0	0
994	1494	1053	2026-07-22 11:03:13.503617	ENTRADA	3	0	0	3	0	0
995	1493	1054	2026-07-22 11:03:13.503617	ENTRADA	14	0	0	14	0	0
996	1492	1055	2026-07-22 11:03:13.503617	ENTRADA	5	0	0	5	0	0
997	1491	1056	2026-07-22 11:03:13.503617	ENTRADA	15	0	0	15	0	0
998	1491	1057	2026-07-27 17:55:56.638414	SALIDA	-13	0	0	2	0	0
999	1493	1058	2026-07-27 17:55:56.638414	SALIDA	-13	0	0	1	0	0
1000	1501	1059	2026-07-30 10:29:30.881522	ENTRADA	1	0	0	1	0	0
1001	1500	1060	2026-07-30 10:29:30.881522	ENTRADA	1	0	0	1	0	0
1002	1499	1061	2026-07-30 10:29:30.881522	ENTRADA	3	0	0	3	0	0
1003	1502	1062	2026-07-30 11:56:56.878	ENTRADA	1	5.5085	5.5085	1	5.5085	5.5085
1004	1504	1063	2026-07-30 12:47:35.508385	ENTRADA	1	12.6271	12.6271	1	12.6271	12.6271
1005	1503	1064	2026-07-30 12:47:35.508385	ENTRADA	1	59.2373	59.2373	1	59.2373	59.2373
1006	1503	1065	2026-07-30 13:08:00.591932	SALIDA	-1	59.2373	-59.2373	0	59.2373	0
1007	1504	1066	2026-07-30 13:08:00.591932	SALIDA	-1	12.6271	-12.6271	0	12.6271	0
1008	1502	1067	2026-07-30 14:35:20.177289	SALIDA	-1	5.5085	-5.5085	0	5.5085	0
1009	1504	1068	2026-07-30 15:06:32.61964	ENTRADA	1	0	0	1	0	0
1010	1503	1069	2026-07-30 15:06:32.61964	ENTRADA	1	0	0	1	0	0
1011	1043	1070	2026-08-03 13:08:27.783722	SALIDA	-3	0	0	7	0	0
1012	1506	1071	2026-08-03 17:17:12.219082	ENTRADA	1	3.3898	3.3898	1	3.3898	3.3898
1013	1505	1072	2026-08-03 17:17:12.219082	ENTRADA	1	5.9322	5.9322	1	5.9322	5.9322
1014	1507	1073	2026-08-05 10:16:28.299049	ENTRADA	4	211.8729	847.4916	4	211.8729	847.4916
1015	903	1074	2026-08-10 12:30:59.193657	SALIDA	-1	15.2542	-15.2542	4	15.2542	61.0168
1016	940	1075	2026-08-10 12:30:59.193657	SALIDA	-1	15.2542	-15.2542	2	15.2542	30.5084
1017	915	1076	2026-08-10 12:30:59.193657	SALIDA	-2	3.6723	-7.3446	12	3.6723	44.0676
1018	1045	1077	2026-08-10 12:30:59.193657	SALIDA	-1	0	0	6	0	0
1019	87	1078	2026-08-10 14:54:04.550615	SALIDA	-1	11.389839	-11.389839	9	11.389839	102.50855
1020	85	1079	2026-08-10 14:54:04.550615	SALIDA	-1	3.3246462	-3.3246462	12	3.3246462	39.895756
1021	1045	1080	2026-08-10 14:54:04.550615	SALIDA	-1	0	0	5	0	0
1022	915	1081	2026-08-10 14:54:04.550615	SALIDA	-2	3.6723	-7.3446	10	3.6723	36.723
1023	901	1082	2026-08-10 14:54:04.550615	SALIDA	-1	11.3305	-11.3305	3	11.3305	33.9915
1024	98	1083	2026-08-10 14:54:04.550615	SALIDA	-1	0	0	1	0	0
1025	94	1084	2026-08-10 14:54:04.550615	SALIDA	-1	0	0	2	0	0
1026	96	1085	2026-08-10 14:54:04.550615	SALIDA	-1	0	0	11	0	0
1027	978	1086	2026-08-10 15:37:47.418842	ENTRADA	1	0	0	1	0	0
1028	976	1087	2026-08-10 15:37:47.418842	ENTRADA	1	0	0	1	0	0
1029	3	1088	2026-08-10 16:02:36.757346	SALIDA	-6	0	0	31	0	0
1030	43	1089	2026-08-10 16:02:36.757346	SALIDA	-1	0	0	14	0	0
1031	61	1090	2026-08-10 16:02:36.757346	SALIDA	-10	0	0	203	0	0
1032	915	1091	2026-08-11 10:05:10.952065	SALIDA	-2	3.6723	-7.3446	8	3.6723	29.3784
1033	733	1092	2026-08-11 10:05:10.952065	SALIDA	-1	0	0	1	0	0
1034	734	1093	2026-08-11 10:05:10.952065	SALIDA	-1	0	0	5	0	0
1035	900	1094	2026-08-11 10:05:10.952065	SALIDA	-3	2.2881	-6.8643	17	2.2881	38.8977
1036	96	1095	2026-08-11 10:05:10.952065	SALIDA	-2	0	0	9	0	0
1037	940	1096	2026-08-11 10:05:10.952065	SALIDA	-1	15.2542	-15.2542	1	15.2542	15.2542
1038	901	1097	2026-08-11 10:05:10.952065	SALIDA	-1	11.3305	-11.3305	2	11.3305	22.661
1039	90	1098	2026-08-12 12:40:20.528335	SALIDA	-4	0	0	4	0	0
1040	77	1099	2026-08-12 12:44:13.014592	SALIDA	-2	0	0	1	0	0
1041	77	1100	2026-08-14 11:01:37.414461	SALIDA	-1	0	0	0	0	0
1042	1512	1101	2026-08-20 13:17:09.600883	ENTRADA	1	63.5593	63.5593	1	63.5593	63.5593
1043	1511	1102	2026-08-20 13:17:09.600883	ENTRADA	1	10.1695	10.1695	1	10.1695	10.1695
1044	1510	1103	2026-08-20 13:18:49.977855	ENTRADA	1	15.2542	15.2542	1	15.2542	15.2542
1045	1059	1104	2026-08-20 13:20:39.680864	ENTRADA	3	2.1186	6.3558	3	2.1186	6.3558
1046	1509	1105	2026-08-20 13:22:19.891325	ENTRADA	1	33.8983	33.8983	1	33.8983	33.8983
1047	1508	1106	2026-08-20 13:24:20.634957	ENTRADA	1	169.4915	169.4915	1	169.4915	169.4915
1048	978	1107	2026-08-21 10:27:28.253496	SALIDA	-1	0	0	0	0	0
1049	976	1108	2026-08-21 10:27:28.253496	SALIDA	-1	0	0	0	0	0
1050	1513	1109	2026-08-21 11:18:36.548188	ENTRADA	70	5.9322	415.254	70	5.9322	415.254
1051	1514	1110	2026-08-21 11:20:31.333759	ENTRADA	3	25	75	3	25	75
1052	1516	1111	2026-08-21 11:23:39.853073	ENTRADA	11	30	330	11	30	330
1053	1515	1112	2026-08-21 11:23:39.853073	ENTRADA	3	75	225	3	75	225
1054	1396	1113	2026-08-21 11:51:39.191539	ENTRADA	2	109.322	218.644	2	109.322	218.644
1055	1399	1114	2026-08-21 12:28:32.777557	ENTRADA	27	157.4153	4250.213	27	157.4153	4250.213
1056	1517	1115	2026-08-21 12:28:32.777557	ENTRADA	1	57.5424	57.5424	1	57.5424	57.5424
1057	1518	1116	2026-08-21 12:28:32.777557	ENTRADA	5	38.0508	190.254	5	38.0508	190.254
1058	1519	1117	2026-08-21 12:28:32.777557	ENTRADA	5	10.0847	50.4235	5	10.0847	50.4235
1059	1520	1118	2026-08-21 12:28:32.777557	ENTRADA	4	10.9322	43.7288	4	10.9322	43.7288
1060	1420	1119	2026-08-21 12:28:32.777557	ENTRADA	1	36.8644	36.8644	1	36.8644	36.8644
1061	1420	1120	2026-08-21 12:32:16.969807	ENTRADA	11	36.8644	405.5084	12	36.8644	442.3728
1062	1401	1121	2026-08-21 12:32:16.969807	ENTRADA	6	10.0847	60.5082	6	10.0847	60.5082
1063	1521	1122	2026-08-21 12:32:16.969807	ENTRADA	8	16.8644	134.9152	8	16.8644	134.9152
1064	60	1123	2026-08-25 11:57:14.637503	SALIDA	-2	0	0	4	0	0
1065	25	1124	2026-08-25 12:24:08.100143	SALIDA	-3	0	0	21	0	0
1066	1514	1125	2026-08-25 12:44:52.941503	SALIDA	-3	25	-75	0	25	0
1067	1516	1126	2026-08-25 12:44:52.941503	SALIDA	-11	30	-330	0	30	0
1068	1515	1127	2026-08-25 12:44:52.941503	SALIDA	-3	75	-225	0	75	0
1069	1399	1128	2026-08-25 12:44:52.941503	SALIDA	-27	157.4153	-4250.213	0	157.4153	0
1070	1513	1129	2026-08-25 12:44:52.941503	SALIDA	-70	5.9322	-415.254	0	5.9322	0
1071	1396	1130	2026-08-25 12:44:52.941503	SALIDA	-2	109.322	-218.644	0	109.322	0
1072	1521	1131	2026-08-25 15:34:05.049595	SALIDA	-8	16.8644	-134.9152	0	16.8644	0
1073	1520	1132	2026-08-25 15:34:05.049595	SALIDA	-4	10.9322	-43.7288	0	10.9322	0
1074	1519	1133	2026-08-25 15:34:05.049595	SALIDA	-5	10.0847	-50.4235	0	10.0847	0
1075	1401	1134	2026-08-25 15:34:05.049595	SALIDA	-6	10.0847	-60.5082	0	10.0847	0
1076	1517	1135	2026-08-25 15:34:05.049595	SALIDA	-1	57.5424	-57.5424	0	57.5424	0
1077	1518	1136	2026-08-25 15:34:05.049595	SALIDA	-5	38.0508	-190.254	0	38.0508	0
1078	1420	1137	2026-08-25 15:34:05.049595	SALIDA	-12	36.8644	-442.3728	0	36.8644	0
1079	1507	1138	2026-08-25 15:36:30.284941	SALIDA	-4	211.8729	-847.4916	0	211.8729	0
1080	1510	1139	2026-08-25 15:42:52.896063	SALIDA	-1	15.2542	-15.2542	0	15.2542	0
1081	1511	1140	2026-08-25 15:42:52.896063	SALIDA	-1	10.1695	-10.1695	0	10.1695	0
1082	1512	1141	2026-08-25 15:42:52.896063	SALIDA	-1	63.5593	-63.5593	0	63.5593	0
1083	90	1142	2026-08-26 10:06:35.897418	ENTRADA	40	8.2627	330.508	44	7.5115457	330.508
1084	1522	1143	2026-08-26 11:56:41.263744	ENTRADA	1	152.5424	152.5424	1	152.5424	152.5424
1085	1523	1144	2026-08-26 12:03:53.882686	ENTRADA	2	12.7119	25.4238	2	12.7119	25.4238
1086	1096	1145	2026-08-26 12:14:19.567912	ENTRADA	1	16.9492	16.9492	1	16.9492	16.9492
1087	1524	1146	2026-08-26 12:14:19.567912	ENTRADA	1	4.661	4.661	1	4.661	4.661
1088	1525	1147	2026-08-26 12:18:08.421302	ENTRADA	1	9.322	9.322	1	9.322	9.322
1089	1526	1148	2026-08-27 16:35:40.483524	ENTRADA	1	76.2712	76.2712	1	76.2712	76.2712
1090	1531	1149	2026-08-27 16:37:18.146614	ENTRADA	30	5.9322	177.966	30	5.9322	177.966
1091	1530	1150	2026-08-27 16:37:18.146614	ENTRADA	1	6.7797	6.7797	1	6.7797	6.7797
1092	1527	1151	2026-08-27 16:38:52.323626	ENTRADA	2	44.661	89.322	2	44.661	89.322
1093	1528	1152	2026-08-27 16:38:52.323626	ENTRADA	2	73.1356	146.2712	2	73.1356	146.2712
1094	1529	1153	2026-08-27 16:38:52.323626	ENTRADA	2	183.5593	367.1186	2	183.5593	367.1186
1095	1514	1154	2026-08-27 16:40:52.739794	ENTRADA	1	25	25	1	25	25
1096	1533	1155	2026-08-28 15:50:03.103457	ENTRADA	1	97.3729	97.3729	1	97.3729	97.3729
1097	1532	1156	2026-08-28 15:50:03.103457	ENTRADA	4	27.0339	108.1356	4	27.0339	108.1356
1098	1534	1157	2026-08-28 16:45:15.173387	ENTRADA	4	14.322	57.288	4	14.322	57.288
1099	1000	1158	2026-09-01 16:16:59.061373	SALIDA	-2	8.6864	-17.3728	60	8.6864	521.184
1100	51	1159	2026-09-01 16:16:59.061373	SALIDA	-1	0	0	108	0	0
1101	709	1160	2026-09-01 16:16:59.061373	SALIDA	-2	0.8475	-1.695	7	0.8475	5.9325
1102	10	1161	2026-09-01 16:16:59.061373	SALIDA	-1	0.9746	-0.9746	3	0.9746	2.9238
1103	1537	1162	2026-09-04 13:04:35.820548	ENTRADA	1	444.9153	444.9153	1	444.9153	444.9153
1104	1536	1163	2026-09-04 13:04:35.820548	ENTRADA	1	444.9153	444.9153	1	444.9153	444.9153
1105	1535	1164	2026-09-04 13:04:35.820548	ENTRADA	1	444.9153	444.9153	1	444.9153	444.9153
1106	1537	1165	2026-09-04 13:08:23.983376	SALIDA	-1	444.9153	-444.9153	0	444.9153	0
1107	1536	1166	2026-09-04 13:08:23.983376	SALIDA	-1	444.9153	-444.9153	0	444.9153	0
1108	1535	1167	2026-09-04 13:08:23.983376	SALIDA	-1	444.9153	-444.9153	0	444.9153	0
1109	1538	1168	2026-09-04 16:04:35.46034	ENTRADA	6	7.2034	43.2204	6	7.2034	43.2204
1110	940	1169	2026-09-04 16:04:35.46034	ENTRADA	3	15.2542	45.7626	4	15.2542	61.0168
1111	1429	1170	2026-09-04 16:04:35.46034	ENTRADA	3	8.4746	25.4238	4	6.35595	25.4238
1112	78	1171	2026-09-04 16:26:04.364233	SALIDA	-1	5.50845	-5.50845	3	5.50845	16.52535
1113	903	1172	2026-09-04 16:26:04.364233	SALIDA	-1	15.2542	-15.2542	3	15.2542	45.7626
1114	734	1173	2026-09-04 16:26:04.364233	SALIDA	-1	0	0	4	0	0
1115	900	1174	2026-09-04 16:26:04.364233	SALIDA	-3	2.2881	-6.8643	14	2.2881	32.0334
1116	940	1175	2026-09-04 16:26:04.364233	SALIDA	-1	15.2542	-15.2542	3	15.2542	45.7626
1117	1538	1176	2026-09-04 16:26:04.364233	SALIDA	-2	7.2034	-14.4068	4	7.2034	28.8136
1118	987	1177	2026-09-04 16:42:13.508646	ENTRADA	1	27.9661	27.9661	1	27.9661	27.9661
1119	986	1178	2026-09-04 16:42:13.508646	ENTRADA	1	27.9661	27.9661	2	13.98305	27.9661
1120	985	1179	2026-09-04 16:42:13.508646	ENTRADA	1	27.9661	27.9661	2	13.98305	27.9661
1121	984	1180	2026-09-04 16:42:13.508646	ENTRADA	1	27.9661	27.9661	1	27.9661	27.9661
1122	987	1181	2026-09-04 16:49:56.282402	SALIDA	-1	27.9661	-27.9661	0	27.9661	0
1123	986	1182	2026-09-04 16:49:56.282402	SALIDA	-1	13.98305	-13.98305	1	13.98305	13.98305
1124	985	1183	2026-09-04 16:49:56.282402	SALIDA	-1	13.98305	-13.98305	1	13.98305	13.98305
1125	984	1184	2026-09-04 16:49:56.282402	SALIDA	-1	27.9661	-27.9661	0	27.9661	0
1126	1404	1185	2026-09-05 10:04:09.243614	ENTRADA	5	30.0847	150.4235	5	30.0847	150.4235
1127	1539	1186	2026-09-05 10:04:09.243614	ENTRADA	1	61.0169	61.0169	1	61.0169	61.0169
1128	1096	1187	2026-09-05 10:04:09.243614	ENTRADA	3	13.5593	40.6779	4	14.406775	57.6271
1129	1540	1188	2026-09-05 10:04:09.243614	ENTRADA	1	8.4746	8.4746	1	8.4746	8.4746
1130	1541	1189	2026-09-05 10:05:17.958769	ENTRADA	3	72.0339	216.1017	3	72.0339	216.1017
1131	1541	1190	2026-09-05 10:31:36.147422	ENTRADA	1	72.0339	72.0339	4	72.0339	288.1356
1132	1404	1191	2026-09-05 10:50:22.923851	SALIDA	-5	30.0847	-150.4235	0	30.0847	0
1133	1541	1192	2026-09-05 10:50:22.923851	SALIDA	-4	72.0339	-288.1356	0	72.0339	0
1134	1539	1193	2026-09-05 10:50:22.923851	SALIDA	-1	61.0169	-61.0169	0	61.0169	0
1135	1096	1194	2026-09-05 10:50:22.923851	SALIDA	-3	14.406775	-43.220325	1	14.406775	14.406775
1136	1540	1195	2026-09-05 10:50:22.923851	SALIDA	-1	8.4746	-8.4746	0	8.4746	0
1137	1303	1196	2026-09-05 10:50:22.923851	SALIDA	-1	0	0	0	0	0
1138	1244	1197	2026-09-05 10:50:22.923851	SALIDA	-1	0	0	0	0	0
1139	1259	1198	2026-09-05 10:50:22.923851	SALIDA	-1	0	0	0	0	0
1140	63	1199	2026-09-05 10:50:22.923851	SALIDA	-1	0	0	2	0	0
1141	1263	1200	2026-09-05 10:50:22.923851	SALIDA	-1	0	0	0	0	0
1142	1205	1201	2026-09-05 10:50:22.923851	SALIDA	-1	0	0	0	0	0
1143	1278	1202	2026-09-05 10:50:22.923851	SALIDA	-1	0	0	0	0	0
1144	58	1203	2026-09-07 17:51:05.791248	SALIDA	-1	0	0	0	0	0
1145	1514	1204	2026-09-08 16:15:53.414374	SALIDA	-1	25	-25	0	25	0
1146	1531	1205	2026-09-08 16:15:53.414374	SALIDA	-30	5.9322	-177.966	0	5.9322	0
1147	1530	1206	2026-09-08 16:15:53.414374	SALIDA	-1	6.7797	-6.7797	0	6.7797	0
1148	1533	1207	2026-09-08 16:19:14.158175	SALIDA	-1	97.3729	-97.3729	0	97.3729	0
1149	1532	1208	2026-09-08 16:19:14.158175	SALIDA	-4	27.0339	-108.1356	0	27.0339	0
1150	1529	1209	2026-09-08 16:19:14.158175	SALIDA	-2	183.5593	-367.1186	0	183.5593	0
1151	1528	1210	2026-09-08 16:19:14.158175	SALIDA	-2	73.1356	-146.2712	0	73.1356	0
1152	1527	1211	2026-09-08 16:19:14.158175	SALIDA	-2	44.661	-89.322	0	44.661	0
1153	1526	1212	2026-09-08 16:19:14.158175	SALIDA	-1	76.2712	-76.2712	0	76.2712	0
1154	1522	1213	2026-09-08 16:19:14.158175	SALIDA	-1	152.5424	-152.5424	0	152.5424	0
1155	1525	1214	2026-09-08 16:25:45.926948	SALIDA	-1	9.322	-9.322	0	9.322	0
1156	1524	1215	2026-09-08 16:25:45.926948	SALIDA	-1	4.661	-4.661	0	4.661	0
1157	1523	1216	2026-09-08 16:25:45.926948	SALIDA	-2	12.7119	-25.4238	0	12.7119	0
1158	1096	1217	2026-09-08 16:25:45.926948	SALIDA	-1	14.406775	-14.406775	0	14.406775	0
1159	60	1218	2026-09-08 16:25:45.926948	SALIDA	-4	0	0	0	0	0
1160	1059	1219	2026-09-08 16:25:45.926948	SALIDA	-3	2.1186	-6.3558	0	2.1186	0
1161	90	1220	2026-09-08 16:29:18.974475	SALIDA	-8	7.5115457	-60.092365	36	7.5115457	270.41565
1162	1226	1221	2026-09-08 18:03:56.108233	SALIDA	-1	0	0	0	0	0
1163	90	1222	2026-09-09 11:29:07.61809	SALIDA	-4	7.5115457	-30.046183	32	7.5115457	240.36946
1164	3	1223	2026-09-11 10:55:45.745719	SALIDA	-9	0	0	22	0	0
1165	691	1224	2026-09-11 10:55:45.745719	SALIDA	-10	0	0	50	0	0
1166	9	1225	2026-09-11 10:55:45.745719	SALIDA	-4	0	0	4	0	0
1167	1544	1226	2026-09-11 17:16:59.861693	ENTRADA	3	0	0	3	0	0
1168	1542	1227	2026-09-11 17:16:59.861693	ENTRADA	1	0	0	1	0	0
1169	1547	1228	2026-09-11 17:16:59.861693	ENTRADA	1	0	0	1	0	0
1170	1548	1229	2026-09-11 17:16:59.861693	ENTRADA	1	0	0	1	0	0
1171	1549	1230	2026-09-11 17:16:59.861693	ENTRADA	1	0	0	1	0	0
1172	1546	1231	2026-09-11 17:16:59.861693	ENTRADA	1	0	0	1	0	0
1173	1545	1232	2026-09-11 17:16:59.861693	ENTRADA	1	0	0	1	0	0
1174	1550	1233	2026-09-11 17:16:59.861693	ENTRADA	1	0	0	1	0	0
1175	3	1234	2026-09-16 10:48:11.017118	SALIDA	-2	0	0	20	0	0
1176	703	1235	2026-09-16 10:48:11.017118	SALIDA	-0.5	3.3051	-1.65255	5.5	3.3051	18.17805
1177	1000	1236	2026-09-18 11:40:08.04564	SALIDA	-3	8.6864	-26.0592	57	8.6864	495.1248
1178	1003	1237	2026-09-18 11:40:08.04564	SALIDA	-4	3.6425097	-14.570039	69	3.6425097	251.33318
1179	49	1238	2026-09-18 11:40:08.04564	SALIDA	-1	0	0	3	0	0
1180	39	1239	2026-09-18 11:40:08.04564	SALIDA	-1	0	0	13	0	0
1181	630	1240	2026-09-18 11:40:08.04564	SALIDA	-4	0	0	0	0	0
1182	1002	1241	2026-09-18 11:40:08.04564	SALIDA	-3	0.3027	-0.9081	39	0.3027	11.8053
1183	1427	1242	2026-09-21 12:28:39.31398	SALIDA	-3	0	0	0	0	0
1184	96	1243	2026-09-21 12:28:39.31398	SALIDA	-2	0	0	7	0	0
1185	900	1244	2026-09-21 12:28:39.31398	SALIDA	-3	2.2881	-6.8643	11	2.2881	25.1691
1186	78	1245	2026-09-21 12:28:39.31398	SALIDA	-1	5.50845	-5.50845	2	5.50845	11.0169
1187	940	1246	2026-09-21 12:28:39.31398	SALIDA	-1	15.2542	-15.2542	2	15.2542	30.5084
1188	83	1247	2026-09-21 12:28:39.31398	SALIDA	-2	0	0	5	0	0
1189	85	1248	2026-09-21 12:28:39.31398	SALIDA	-3	3.3246462	-9.973939	9	3.3246462	29.921816
1190	735	1249	2026-09-21 12:28:39.31398	SALIDA	-1	2.57624	-2.57624	24	2.57624	61.82976
1191	98	1250	2026-09-21 12:28:39.31398	SALIDA	-1	0	0	0	0	0
1192	901	1251	2026-09-21 12:28:39.31398	SALIDA	-1	11.3305	-11.3305	1	11.3305	11.3305
1193	1547	1252	2026-09-21 12:28:39.31398	SALIDA	-1	0	0	0	0	0
1194	94	1253	2026-09-21 12:28:39.31398	SALIDA	-1	0	0	1	0	0
1195	1045	1254	2026-09-21 12:28:39.31398	SALIDA	-1	0	0	4	0	0
1196	90	1255	2026-09-21 12:28:39.31398	SALIDA	-4	7.5115457	-30.046183	28	7.5115457	210.32327
1197	90	1256	2026-09-21 12:30:28.468041	SALIDA	-4	7.5115457	-30.046183	24	7.5115457	180.2771
1198	970	1257	2026-09-22 15:42:06.592133	ENTRADA	1	74.5763	74.5763	2	37.28815	74.5763
1199	969	1258	2026-09-22 15:42:06.592133	ENTRADA	1	33.8983	33.8983	2	16.94915	33.8983
1200	1394	1259	2026-09-22 16:14:25.92814	ENTRADA	6	8.4068	50.4408	6	8.4068	50.4408
1201	1553	1260	2026-09-22 16:28:30.94217	ENTRADA	1	3.8136	3.8136	1	3.8136	3.8136
1202	1552	1261	2026-09-22 16:28:30.94217	ENTRADA	25	0.5763	14.4075	25	0.5763	14.4075
1203	1551	1262	2026-09-22 16:28:30.94217	ENTRADA	6	11.0169	66.1014	6	11.0169	66.1014
1204	1554	1263	2026-09-22 17:07:45.341792	ENTRADA	1	42.3729	42.3729	1	42.3729	42.3729
1205	1003	1264	2026-09-23 12:27:35.144698	SALIDA	-12	3.6425097	-43.710117	57	3.6425097	207.62305
1206	709	1265	2026-09-23 12:27:35.144698	SALIDA	-1	0.8475	-0.8475	6	0.8475	5.085
1207	51	1266	2026-09-23 12:27:35.144698	SALIDA	-2	0	0	106	0	0
1208	50	1267	2026-09-23 12:27:35.144698	SALIDA	-2	0	0	100	0	0
1209	27	1268	2026-09-23 12:27:35.144698	SALIDA	-1	0	0	15	0	0
1210	1000	1269	2026-09-23 12:27:35.144698	SALIDA	-6	8.6864	-52.1184	51	8.6864	443.0064
1211	43	1270	2026-09-23 12:27:35.144698	SALIDA	-1	0	0	13	0	0
1212	1555	1271	2026-09-24 12:40:47.949826	ENTRADA	8	21.1864	169.4912	8	21.1864	169.4912
1213	1556	1272	2026-09-24 12:42:44.774882	ENTRADA	2	29.661	59.322	2	29.661	59.322
1214	1557	1273	2026-09-24 12:42:44.774882	ENTRADA	6	4.2373	25.4238	6	4.2373	25.4238
1215	1513	1274	2026-09-24 12:43:46.41866	ENTRADA	1	745.7627	745.7627	1	745.7627	745.7627
1216	1558	1275	2026-09-24 12:45:59.37356	ENTRADA	2	24.4915	48.983	2	24.4915	48.983
1217	1559	1276	2026-09-24 12:45:59.37356	ENTRADA	4	10.5932	42.3728	4	10.5932	42.3728
1218	1560	1277	2026-09-24 12:45:59.37356	ENTRADA	3	84.661	253.983	3	84.661	253.983
1219	1561	1278	2026-09-24 12:45:59.37356	ENTRADA	6	5.5085	33.051	6	5.5085	33.051
1220	1559	1279	2026-09-24 12:47:53.91602	ENTRADA	11	5.5085	60.5935	15	6.86442	102.9663
1221	1562	1280	2026-09-24 12:50:12.687309	ENTRADA	1	38.1356	38.1356	1	38.1356	38.1356
1222	1563	1281	2026-09-24 12:50:12.687309	ENTRADA	1	42.3729	42.3729	1	42.3729	42.3729
1223	1564	1282	2026-09-24 12:51:14.686168	ENTRADA	2	22.8814	45.7628	2	22.8814	45.7628
1224	1565	1283	2026-09-25 10:50:36.789061	ENTRADA	2	5.2542	10.5084	2	5.2542	10.5084
1225	1417	1284	2026-09-25 10:54:04.152153	ENTRADA	25	0.3898	9.745	35	0.3898	13.643
1226	1566	1285	2026-09-25 10:54:04.152153	ENTRADA	10	0.678	6.78	10	0.678	6.78
1227	1417	1286	2026-09-28 15:03:07.388801	SALIDA	-20	0.3898	-7.796	15	0.3898	5.847
1228	17	1287	2026-09-28 15:50:26.582826	SALIDA	-1	2.03392	-2.03392	4	2.03392	8.13568
1229	16	1288	2026-09-28 15:50:26.582826	SALIDA	-1	2.03392	-2.03392	3	2.03392	6.10176
1230	41	1289	2026-09-28 15:50:26.582826	SALIDA	-1	0	0	0	0	0
1231	997	1290	2026-09-28 15:50:26.582826	SALIDA	-1	2.2203	-2.2203	2	2.2203	4.4406
1232	50	1291	2026-09-28 15:50:26.582826	SALIDA	-1	0	0	99	0	0
1233	1565	1292	2026-09-28 15:50:26.582826	SALIDA	-1	5.2542	-5.2542	1	5.2542	5.2542
1234	706	1293	2026-09-28 15:50:26.582826	SALIDA	-1	0	0	2	0	0
1235	6	1294	2026-09-28 15:50:26.582826	SALIDA	-1	0	0	3	0	0
1236	9	1295	2026-09-28 15:50:26.582826	SALIDA	-1	0	0	3	0	0
1237	709	1296	2026-09-28 15:50:26.582826	SALIDA	-1	0.8475	-0.8475	5	0.8475	4.2375
1238	1575	1297	2026-10-01 12:06:04.736155	ENTRADA	1	0	0	1	0	0
1239	1574	1298	2026-10-01 12:06:04.736155	ENTRADA	1	0	0	1	0	0
1240	1573	1299	2026-10-01 12:06:04.736155	ENTRADA	1	0	0	1	0	0
1241	1572	1300	2026-10-01 12:06:04.736155	ENTRADA	1	0	0	1	0	0
1242	1571	1301	2026-10-01 12:06:04.736155	ENTRADA	1	0	0	1	0	0
1243	1570	1302	2026-10-01 12:06:04.736155	ENTRADA	1	0	0	1	0	0
1244	1000	1303	2026-10-01 15:50:38.465284	SALIDA	-4	8.6864	-34.7456	47	8.6864	408.2608
1245	90	1304	2026-10-01 15:50:38.465284	SALIDA	-4	7.5115457	-30.046183	20	7.5115457	150.23091
1246	86	1305	2026-10-01 15:50:38.465284	SALIDA	-6	0.98304	-5.89824	13	0.98304	12.77952
1247	78	1306	2026-10-01 15:50:38.465284	SALIDA	-1	5.50845	-5.50845	1	5.50845	5.50845
1248	735	1307	2026-10-01 15:50:38.465284	SALIDA	-1	2.57624	-2.57624	23	2.57624	59.25352
1249	1000	1308	2026-10-02 10:35:22.028214	SALIDA	-5	8.6864	-43.432	42	8.6864	364.8288
1250	1003	1309	2026-10-02 10:35:22.028214	SALIDA	-5	3.6425097	-18.21255	52	3.6425097	189.4105
1251	62	1310	2026-10-02 10:35:22.028214	SALIDA	-4	0	0	0	0	0
1252	1000	1311	2026-10-02 16:21:34.470878	SALIDA	-10	8.6864	-86.864	32	8.6864	277.9648
1253	1394	1312	2026-10-03 12:04:59.127372	SALIDA	-6	8.4068	-50.4408	0	8.4068	0
1254	1560	1313	2026-10-03 12:04:59.127372	SALIDA	-3	84.661	-253.983	0	84.661	0
1255	1558	1314	2026-10-03 12:04:59.127372	SALIDA	-2	24.4915	-48.983	0	24.4915	0
1256	1555	1315	2026-10-03 12:04:59.127372	SALIDA	-8	21.1864	-169.4912	0	21.1864	0
1257	1556	1316	2026-10-03 12:04:59.127372	SALIDA	-2	29.661	-59.322	0	29.661	0
1258	1513	1317	2026-10-03 12:04:59.127372	SALIDA	-1	745.7627	-745.7627	0	745.7627	0
1259	1557	1318	2026-10-03 12:04:59.127372	SALIDA	-6	4.2373	-25.4238	0	4.2373	0
1260	1561	1319	2026-10-03 12:10:36.259344	SALIDA	-6	5.5085	-33.051	0	5.5085	0
1261	1559	1320	2026-10-03 12:10:36.259344	SALIDA	-15	6.86442	-102.9663	0	6.86442	0
1262	1564	1321	2026-10-03 12:10:36.259344	SALIDA	-2	22.8814	-45.7628	0	22.8814	0
1263	1563	1322	2026-10-03 12:10:36.259344	SALIDA	-1	42.3729	-42.3729	0	42.3729	0
1264	1562	1323	2026-10-03 12:10:36.259344	SALIDA	-1	38.1356	-38.1356	0	38.1356	0
1265	90	1324	2026-10-05 09:37:47.408936	SALIDA	-4	7.5115457	-30.046183	16	7.5115457	120.18473
1266	982	1325	2026-10-05 15:32:18.223693	SALIDA	-1	0	0	0	0	0
1267	1576	1326	2026-10-06 15:38:54.70275	ENTRADA	4	3.3898	13.5592	4	3.3898	13.5592
1268	1577	1327	2026-10-06 15:40:31.474444	ENTRADA	1	13.9831	13.9831	1	13.9831	13.9831
1269	1417	1328	2026-10-06 15:40:31.474444	ENTRADA	100	0.3898	38.98	115	0.3898	44.827
1270	1579	1329	2026-10-06 15:42:30.753569	ENTRADA	10	0.4237	4.237	10	0.4237	4.237
1271	1578	1330	2026-10-06 15:42:30.753569	ENTRADA	50	0.3153	15.765	50	0.3153	15.765
1272	1580	1331	2026-10-06 15:42:30.753569	ENTRADA	6	8.8983	53.3898	6	8.8983	53.3898
1273	50	1332	2026-10-06 16:19:35.965124	SALIDA	-3	0	0	96	0	0
1274	15	1333	2026-10-06 16:19:35.965124	SALIDA	-1	1.6949	-1.6949	5	1.6949	8.4745
1275	15	1334	2026-10-06 16:19:35.965124	SALIDA	-1	1.6949	-1.6949	4	1.6949	6.7796
1276	13	1335	2026-10-06 16:19:35.965124	SALIDA	-1	1.4527714	-1.4527714	6	1.4527714	8.716628
1277	1002	1336	2026-10-06 16:19:35.965124	SALIDA	-3	0.3027	-0.9081	36	0.3027	10.8972
1278	1578	1337	2026-10-06 16:19:35.965124	SALIDA	-3	0.3153	-0.9459	47	0.3153	14.8191
1279	1580	1338	2026-10-06 16:19:35.965124	SALIDA	-2	8.8983	-17.7966	4	8.8983	35.5932
1280	46	1339	2026-10-06 16:19:35.965124	SALIDA	-1	0	0	3	0	0
1281	693	1340	2026-10-06 16:19:35.965124	SALIDA	-3	0	0	2	0	0
1282	24	1341	2026-10-06 16:19:35.965124	SALIDA	-1	0	0	9	0	0
1283	1577	1342	2026-10-06 16:20:59.530656	SALIDA	-1	13.9831	-13.9831	0	13.9831	0
1284	20	1343	2026-10-06 16:20:59.530656	SALIDA	-3	0	0	82	0	0
1285	1000	1344	2026-10-06 16:48:47.83777	SALIDA	-2	8.6864	-17.3728	30	8.6864	260.592
1286	63	1345	2026-10-06 16:48:47.83777	SALIDA	-2	0	0	0	0	0
1287	709	1346	2026-10-06 16:48:47.83777	SALIDA	-2	0.8475	-1.695	3	0.8475	2.5425
1288	1578	1347	2026-10-06 16:48:47.83777	SALIDA	-2	0.3153	-0.6306	45	0.3153	14.1885
1289	1002	1348	2026-10-06 16:48:47.83777	SALIDA	-2	0.3027	-0.6054	34	0.3027	10.2918
1290	1580	1349	2026-10-06 16:48:47.83777	SALIDA	-3	8.8983	-26.6949	1	8.8983	8.8983
1291	1551	1350	2026-10-06 16:48:47.83777	SALIDA	-6	11.0169	-66.1014	0	11.0169	0
1292	1003	1351	2026-10-06 16:48:47.83777	SALIDA	-12	3.6425097	-43.710117	40	3.6425097	145.7004
1293	1553	1352	2026-10-06 16:48:47.83777	SALIDA	-1	3.8136	-3.8136	0	3.8136	0
1294	65	1353	2026-10-06 16:48:47.83777	SALIDA	-2	0	0	1	0	0
1295	1565	1354	2026-10-06 16:48:47.83777	SALIDA	-1	5.2542	-5.2542	0	5.2542	0
1296	28	1355	2026-10-06 16:48:47.83777	SALIDA	-2	0	0	5	0	0
1297	26	1356	2026-10-06 16:48:47.83777	SALIDA	-2	0	0	15	0	0
1298	1552	1357	2026-10-06 16:48:47.83777	SALIDA	-6	0.5763	-3.4578	19	0.5763	10.9497
1299	38	1358	2026-10-06 16:48:47.83777	SALIDA	-2	0	0	2	0	0
1300	1566	1359	2026-10-06 16:48:47.83777	SALIDA	-10	0.678	-6.78	0	0.678	0
1301	703	1360	2026-10-07 17:31:29.514212	SALIDA	-0.5	3.3051	-1.65255	5	3.3051	16.5255
1302	1581	1361	2026-10-10 10:48:01.645324	ENTRADA	1	114.4068	114.4068	1	114.4068	114.4068
1303	1581	1362	2026-10-10 10:57:44.505884	SALIDA	-1	114.4068	-114.4068	0	114.4068	0
1304	1005	1363	2026-10-13 10:58:31.552761	SALIDA	-10	18.7288	-187.288	79	18.7288	1479.5752
1305	1006	1364	2026-10-13 10:58:31.552761	SALIDA	-20	9.3644	-187.288	156	9.3644	1460.8464
1306	940	1365	2026-10-13 12:25:28.012391	SALIDA	-1	15.2542	-15.2542	1	15.2542	15.2542
1307	735	1366	2026-10-13 12:25:28.012391	SALIDA	-1	2.57624	-2.57624	22	2.57624	56.67728
1308	903	1367	2026-10-13 12:25:28.012391	SALIDA	-1	15.2542	-15.2542	2	15.2542	30.5084
1309	1576	1368	2026-10-13 12:25:28.012391	SALIDA	-2	3.3898	-6.7796	2	3.3898	6.7796
1310	901	1369	2026-10-13 12:25:28.012391	SALIDA	-1	11.3305	-11.3305	0	11.3305	0
1311	1429	1370	2026-10-13 12:25:28.012391	SALIDA	-1	6.35595	-6.35595	3	6.35595	19.06785
1312	1000	1371	2026-10-15 15:48:13.915468	SALIDA	-6	8.6864	-52.1184	24	8.6864	208.4736
1313	1586	1372	2026-10-15 16:45:27.187081	ENTRADA	1	30.5085	30.5085	1	30.5085	30.5085
1314	1585	1373	2026-10-15 16:45:27.187081	ENTRADA	1	19.9153	19.9153	1	19.9153	19.9153
1315	1584	1374	2026-10-15 16:45:27.187081	ENTRADA	1	30.5085	30.5085	1	30.5085	30.5085
1316	1583	1375	2026-10-15 16:45:27.187081	ENTRADA	1	30.5085	30.5085	1	30.5085	30.5085
1317	1582	1376	2026-10-15 16:45:27.187081	ENTRADA	1	19.9153	19.9153	1	19.9153	19.9153
1318	1585	1377	2026-10-15 17:02:39.525448	SALIDA	-1	19.9153	-19.9153	0	19.9153	0
1319	1584	1378	2026-10-15 17:02:39.525448	SALIDA	-1	30.5085	-30.5085	0	30.5085	0
1320	1583	1379	2026-10-15 17:02:39.525448	SALIDA	-1	30.5085	-30.5085	0	30.5085	0
1321	1582	1380	2026-10-15 17:02:39.525448	SALIDA	-1	19.9153	-19.9153	0	19.9153	0
1322	23	1381	2026-10-17 10:10:47.20971	SALIDA	-2	0	0	22	0	0
1323	46	1382	2026-10-17 10:10:47.20971	SALIDA	-1	0	0	2	0	0
1324	50	1383	2026-10-17 10:10:47.20971	SALIDA	-2	0	0	94	0	0
1325	20	1384	2026-10-17 10:10:47.20971	SALIDA	-2	0	0	80	0	0
1326	693	1385	2026-10-17 10:10:47.20971	SALIDA	-1	0	0	1	0	0
1327	7	1386	2026-10-17 10:10:47.20971	SALIDA	-1	0	0	3	0	0
1328	1429	1387	2026-10-17 12:29:21.187403	SALIDA	-1	6.35595	-6.35595	2	6.35595	12.7119
1329	999	1388	2026-10-17 12:55:32.298105	SALIDA	-1	0.9161	-0.9161	8	0.9161	7.3288
1330	1000	1389	2026-10-20 10:36:52.565523	SALIDA	-3	8.6864	-26.0592	21	8.6864	182.4144
1331	1003	1390	2026-10-23 12:08:14.04034	SALIDA	-3	3.6425097	-10.927529	37	3.6425097	134.77286
1332	1003	1391	2026-10-23 15:42:30.815367	SALIDA	-7	3.6425097	-25.497568	30	3.6425097	109.27529
1333	994	1392	2026-10-23 15:42:30.815367	SALIDA	-1	7.9661	-7.9661	1	7.9661	7.9661
1334	706	1393	2026-10-23 15:42:30.815367	SALIDA	-1	0	0	1	0	0
1335	6	1394	2026-10-23 15:42:30.815367	SALIDA	-1	0	0	2	0	0
1336	691	1395	2026-10-23 15:42:30.815367	SALIDA	-12	0	0	38	0	0
1337	51	1396	2026-10-23 15:42:30.815367	SALIDA	-2	0	0	104	0	0
1338	27	1397	2026-10-23 15:42:30.815367	SALIDA	-1	0	0	14	0	0
1339	90	1398	2026-10-30 15:08:35.641917	SALIDA	-4	7.5115457	-30.046183	12	7.5115457	90.13855
1340	703	1399	2026-10-30 15:43:18.587463	SALIDA	-1	3.3051	-3.3051	4	3.3051	13.2204
1341	45	1400	2026-10-30 15:43:18.587463	SALIDA	-3	0	0	36	0	0
1342	1579	1401	2026-10-30 15:43:18.587463	SALIDA	-2	0.4237	-0.8474	8	0.4237	3.3896
1343	1578	1402	2026-10-30 15:43:18.587463	SALIDA	-2	0.3153	-0.6306	43	0.3153	13.5579
1344	1002	1403	2026-10-30 15:43:18.587463	SALIDA	-2	0.3027	-0.6054	32	0.3027	9.6864
1345	11	1404	2026-10-30 15:43:18.587463	SALIDA	-1	1.6949	-1.6949	5	1.6949	8.4745
1346	19	1405	2026-10-30 15:43:18.587463	SALIDA	-1	2.03392	-2.03392	4	2.03392	8.13568
1347	18	1406	2026-10-30 15:43:18.587463	SALIDA	-1	2.03392	-2.03392	4	2.03392	8.13568
1348	17	1407	2026-10-30 15:43:18.587463	SALIDA	-1	2.03392	-2.03392	3	2.03392	6.10176
1349	16	1408	2026-10-30 15:43:18.587463	SALIDA	-1	2.03392	-2.03392	2	2.03392	4.06784
1350	707	1409	2026-10-30 15:43:18.587463	SALIDA	-1	0	0	1	0	0
1351	20	1410	2026-10-30 15:43:18.587463	SALIDA	-3	0	0	77	0	0
1352	23	1411	2026-10-30 15:43:18.587463	SALIDA	-1	0	0	21	0	0
1353	50	1412	2026-10-30 15:43:18.587463	SALIDA	-1	0	0	93	0	0
1354	940	1413	2026-10-30 15:46:58.398969	SALIDA	-1	15.2542	-15.2542	0	15.2542	0
1355	735	1414	2026-10-30 15:46:58.398969	SALIDA	-1	2.57624	-2.57624	21	2.57624	54.10104
1356	79	1415	2026-10-30 15:46:58.398969	SALIDA	-2	0	0	0	0	0
1357	80	1416	2026-10-30 15:46:58.398969	SALIDA	-2	0	0	25	0	0
1358	734	1417	2026-10-30 15:46:58.398969	SALIDA	-1	0	0	3	0	0
1359	902	1418	2026-10-30 15:46:58.398969	SALIDA	-2	2.5424	-5.0848	4	2.5424	10.1696
1360	1000	1419	2026-10-30 16:10:47.028064	SALIDA	-2	8.6864	-17.3728	19	8.6864	165.0416
1361	50	1420	2026-10-30 16:10:47.028064	SALIDA	-1	0	0	92	0	0
1362	995	1421	2026-10-30 16:10:47.028064	SALIDA	-1	3.5169	-3.5169	4	3.5169	14.0676
1363	1432	1422	2026-10-30 16:10:47.028064	SALIDA	-1	0	0	0	0	0
1364	1003	1423	2026-10-30 16:10:47.028064	SALIDA	-2	3.6425097	-7.2850194	28	3.6425097	101.99027
1365	25	1424	2026-10-30 16:10:47.028064	SALIDA	-1	0	0	20	0	0
1366	994	1425	2026-10-30 16:10:47.028064	SALIDA	-1	7.9661	-7.9661	0	7.9661	0
1367	103	1426	2026-11-06 15:06:44.876856	SALIDA	-12	0	0	48	0	0
1368	1006	1427	2026-11-06 15:18:09.186701	SALIDA	-44	9.3644	-412.0336	112	9.3644	1048.8127
1369	1005	1428	2026-11-06 15:18:09.186701	SALIDA	-22	18.7288	-412.0336	57	18.7288	1067.5416
1370	1155	1429	2026-11-07 12:25:28.877682	SALIDA	-1	0	0	0	0	0
1371	1590	1430	2026-11-11 12:09:37.926343	ENTRADA	1	402.5424	402.5424	1	402.5424	402.5424
1372	1589	1431	2026-11-11 12:09:37.926343	ENTRADA	1	792.3729	792.3729	1	792.3729	792.3729
1373	1588	1432	2026-11-11 12:09:37.926343	ENTRADA	1	792.3729	792.3729	1	792.3729	792.3729
1374	1587	1433	2026-11-11 12:09:37.926343	ENTRADA	1	677.1186	677.1186	1	677.1186	677.1186
1375	1590	1434	2026-11-11 12:25:05.330283	SALIDA	-1	402.5424	-402.5424	0	402.5424	0
1376	1589	1435	2026-11-11 12:25:05.330283	SALIDA	-1	792.3729	-792.3729	0	792.3729	0
1377	1588	1436	2026-11-11 12:25:05.330283	SALIDA	-1	792.3729	-792.3729	0	792.3729	0
1378	1587	1437	2026-11-11 12:25:05.330283	SALIDA	-1	677.1186	-677.1186	0	677.1186	0
1379	1592	1438	2026-11-11 12:45:33.469605	ENTRADA	2	8.4746	16.9492	2	8.4746	16.9492
1380	1591	1439	2026-11-11 12:45:33.469605	ENTRADA	3	12.7119	38.1357	3	12.7119	38.1357
1381	1592	1440	2026-11-11 12:48:44.765208	SALIDA	-1	8.4746	-8.4746	1	8.4746	8.4746
1382	1389	1441	2026-11-11 16:54:30.614422	ENTRADA	3	295.7627	887.2881	3	295.7627	887.2881
1383	1393	1442	2026-11-11 17:01:19.417114	ENTRADA	5	202.3898	1011.949	5	202.3898	1011.949
1384	1390	1443	2026-11-11 17:01:19.417114	ENTRADA	3	59.2373	177.7119	3	59.2373	177.7119
1385	1594	1444	2026-11-11 17:07:41.092492	ENTRADA	40.32	31.3559	1264.2699	40.32	31.3559	1264.2699
1386	1593	1445	2026-11-11 17:07:41.092492	ENTRADA	12.96	17.6695	228.99672	12.96	17.6695	228.99672
1387	872	1446	2026-11-12 14:45:59.388669	ENTRADA	1	0	0	1	0	0
1388	872	1447	2026-11-12 14:47:32.774974	SALIDA	-1	0	0	0	0	0
1389	1595	1448	2026-11-13 13:03:07.693745	ENTRADA	1	0	0	1	0	0
1390	1595	1449	2026-11-13 13:04:45.373415	SALIDA	-1	0	0	0	0	0
1391	758	1450	2026-11-13 13:04:45.373415	SALIDA	-1	0	0	0	0	0
1392	987	1451	2026-11-18 14:58:16.842525	ENTRADA	1	27.9661	27.9661	1	27.9661	27.9661
1393	987	1452	2026-11-18 15:03:26.936846	SALIDA	-1	27.9661	-27.9661	0	27.9661	0
1394	970	1453	2026-11-20 10:08:00.75521	SALIDA	-2	37.28815	-74.5763	0	37.28815	0
1395	1000	1454	2026-11-23 09:52:27.660288	SALIDA	-6	8.6864	-52.1184	13	8.6864	112.9232
1396	703	1455	2026-11-23 09:52:27.660288	SALIDA	-1	3.3051	-3.3051	3	3.3051	9.9153
1397	22	1456	2026-11-23 09:52:27.660288	SALIDA	-4	0	0	11	0	0
1398	20	1457	2026-11-23 09:52:27.660288	SALIDA	-6	0	0	71	0	0
1399	34	1458	2026-11-23 09:52:27.660288	SALIDA	-1	0	0	10	0	0
1400	1003	1459	2026-11-23 09:52:27.660288	SALIDA	-12	3.6425097	-43.710117	16	3.6425097	58.280155
1401	996	1460	2026-11-23 09:52:27.660288	SALIDA	-2	2.7034	-5.4068	58	2.7034	156.7972
1402	1113	1461	2026-11-25 15:15:30.186165	SALIDA	-2	0	0	9	0	0
1403	1101	1462	2026-11-25 15:15:30.186165	SALIDA	-3	0	0	20	0	0
1404	18	1463	2026-11-25 17:30:38.903878	SALIDA	-1	2.03392	-2.03392	3	2.03392	6.10176
1405	16	1464	2026-11-25 17:30:38.903878	SALIDA	-1	2.03392	-2.03392	1	2.03392	2.03392
1406	940	1465	2026-11-26 12:21:40.179641	ENTRADA	2	15.2542	30.5084	2	15.2542	30.5084
1407	940	1466	2026-11-26 12:24:53.935067	SALIDA	-1	15.2542	-15.2542	1	15.2542	15.2542
1408	950	1467	2026-11-26 18:05:08.250687	SALIDA	-1	0	0	0	0	0
1409	952	1468	2026-11-26 18:05:08.250687	SALIDA	-1	0	0	0	0	0
1410	949	1469	2026-11-26 18:05:08.250687	SALIDA	-1	0	0	0	0	0
1411	850	1470	2026-11-30 15:55:47.528977	SALIDA	-1	0	0	0	0	0
1412	1006	1471	2026-12-01 17:00:22.338732	SALIDA	-8	9.3644	-74.9152	104	9.3644	973.8976
1413	1005	1472	2026-12-01 17:00:22.338732	SALIDA	-4	18.7288	-74.9152	53	18.7288	992.6264
1414	1000	1473	2026-12-02 15:45:06.607251	SALIDA	-2	8.6864	-17.3728	11	8.6864	95.5504
1415	1000	1474	2026-12-02 15:58:17.942751	SALIDA	-4	8.6864	-34.7456	7	8.6864	60.8048
1416	1045	1475	2026-12-02 16:46:51.229075	SALIDA	-1	0	0	3	0	0
1417	940	1476	2026-12-02 16:46:51.229075	SALIDA	-1	15.2542	-15.2542	0	15.2542	0
1418	83	1477	2026-12-02 16:46:51.229075	SALIDA	-1	0	0	4	0	0
1419	735	1478	2026-12-02 16:46:51.229075	SALIDA	-1	2.57624	-2.57624	20	2.57624	51.5248
1420	900	1479	2026-12-02 16:46:51.229075	SALIDA	-3	2.2881	-6.8643	8	2.2881	18.3048
1421	1429	1480	2026-12-02 16:46:51.229075	SALIDA	-2	6.35595	-12.7119	0	6.35595	0
1422	1000	1481	2026-12-02 16:48:40.063324	SALIDA	-6	8.6864	-52.1184	1	8.6864	8.6864
1423	45	1482	2026-12-02 16:48:40.063324	SALIDA	-2	0	0	34	0	0
1424	10	1483	2026-12-02 16:48:40.063324	SALIDA	-1	0.9746	-0.9746	2	0.9746	1.9492
1425	900	1484	2026-12-02 16:50:20.411862	SALIDA	-3	2.2881	-6.8643	5	2.2881	11.4405
1426	40	1485	2026-12-04 09:25:30.537826	SALIDA	-1	0	0	2	0	0
1427	86	1486	2026-12-04 09:26:38.911439	SALIDA	-6	0.98304	-5.89824	7	0.98304	6.88128
1428	86	1487	2026-12-10 15:08:19.782065	SALIDA	-6	0.98304	-5.89824	1	0.98304	0.98304
\.


--
-- TOC entry 5220 (class 0 OID 17292)
-- Dependencies: 230
-- Data for Name: movimientos_cabecera; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.movimientos_cabecera (id, fecha, tipo_operacion, tipo_comprobante, numero_comprobante, observaciones, tercero_id, estado, moneda, tipo_cambio, serie_comprobante, codigo_operacion_sunat, area_id, proyecto_id, centro_costo_id, documento_pdf, usuario_id) FROM stdin;
42	2026-06-16 16:03:58.498786	ENTRADA	00	00APERTURA	APERTURA ALMACEN INFORMATICA	535	CONFIRMADO	PEN	1	2026	07	2	2	167	\N	4
1	2026-05-20 14:42:50.423995	ENTRADA	01	0000999999	PRUEBANOTAS	1	ANULADO	PEN	1	F001	02	1	1	1	/uploads/comprobantes/1779306170341-5593429.pdf	1
43	2026-06-16 16:30:21.302535	SALIDA	13	0000000001	PARTE DEL REQUERIMIENTO N°001 (GABRIELA DURAND)	487	CONFIRMADO	PEN	1	2026	08	8	3	54	\N	4
2	2026-05-21 12:46:14.893713	ENTRADA	00			535	ANULADO	PEN	1		07	2	2	2	\N	1
3	2026-05-21 13:05:42.468177	ENTRADA	00	00APERTURA	APERTURA ALMACÉN	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
44	2026-06-16 17:42:10.995043	SALIDA	00		ARCHIVADOR PARA CARGOS DE ENTREGA BRIGHTON	534	CONFIRMADO	PEN	1	2026	08	2	3	7	\N	4
5	2026-05-22 17:10:22.647283	ENTRADA	00	00APERTURA	APERTURA ALMACEN	535	CONFIRMADO	PEN	1		07	2	2	2	\N	4
6	2026-05-25 11:22:06.772049	SALIDA	13	0000000018	REQUERIMIENTO RRHH 7/5/26; PENDIENTE EL JABON LIQUIDO Y LAVAVAJILLA	522	CONFIRMADO	PEN	1	2026	08	4	3	8	/uploads/comprobantes/1779726126713-484508059.pdf	4
7	2026-05-25 14:21:08.297925	SALIDA	13			535	CONFIRMADO	PEN	1		08	2	3	7	\N	4
4	2026-05-21 13:09:04.145738	SALIDA	13	0000000108		507	ANULADO	PEN	1	2026	08	3	3	3	\N	1
8	2026-05-25 16:56:25.450956	ENTRADA	00	00APERTURA	APERTURA DE ALMACEN	535	CONFIRMADO	PEN	1		07	2	2	2	\N	4
9	2026-05-25 17:15:21.16148	ENTRADA	00	00APERTURA	APERTURA ALMACEN	535	CONFIRMADO	PEN	1		07	2	2	2	\N	4
10	2026-05-25 17:25:00.76015	ENTRADA	00	00APERTURA	APERTURA ALMACEN	535	CONFIRMADO	PEN	1		07	2	2	2	\N	4
11	2026-05-26 15:28:18.447053	SALIDA	00		PARA MANTENIMIENTO DE MAQUETA	516	CONFIRMADO	PEN	1		08	5	3	9	\N	4
13	2026-05-27 13:57:45.432599	ENTRADA	00	00APERTURA	APERTURA ALMACEN	535	CONFIRMADO	PEN	1		07	2	2	2	\N	4
45	2026-06-16 17:51:03.697311	SALIDA	00	0000001000	15/06/26 ENTREGADO , PAÑO AZUL	516	CONFIRMADO	PEN	1	2026	08	5	3	8	\N	4
14	2026-05-27 14:25:07.948745	ENTRADA	00	00APERTURA	APERTURA ALMACEN	535	CONFIRMADO	PEN	1		07	2	2	166	\N	4
15	2026-05-28 09:25:53.952304	SALIDA	13	0000000002		507	CONFIRMADO	PEN	1	2026	08	3	\N	78	\N	4
16	2026-05-28 09:44:18.742197	SALIDA	00		MANTENIMIENTO DE MAQUETA	516	CONFIRMADO	PEN	1	2026	08	5	3	163	\N	4
17	2026-05-28 10:05:47.613194	SALIDA	00	0000001001		532	CONFIRMADO	PEN	1	2026	08	4	3	8	\N	4
18	2026-05-28 17:59:37.49849	SALIDA	00	0000001000	PARA MANTENIMIENTO DE MAQUETA	516	CONFIRMADO	PEN	1	2026	08	5	3	163	\N	4
19	2026-06-01 11:19:01.010088	SALIDA	13	0000000027		531	CONFIRMADO	PEN	1	2026	08	7	3	7	\N	4
20	2026-06-01 11:26:02.190531	SALIDA	13	0000000022		484	CONFIRMADO	PEN	1	2026	08	4	3	8	/uploads/comprobantes/1780331162134-434430623.pdf	4
21	2026-06-01 11:42:04.900892	SALIDA	00		1 paquete de hojas bond a Gabriela Durand	487	CONFIRMADO	PEN	1		08	8	3	7	\N	4
22	2026-06-01 12:39:00.047543	SALIDA	00	0000001003	EL SEPARADOR CONTIENE 22 UND	494	CONFIRMADO	PEN	1	2026	08	10	3	7	\N	4
23	2026-06-01 13:01:48.610941	SALIDA	00	0000001004		498	CONFIRMADO	PEN	1	2026	08	8	3	73	\N	4
24	2026-06-01 13:04:13.637734	SALIDA	00	0000001002	SE LE DIO AL ÁREA COMERCIAL PARA UN CLIENTE, ESTE PRODUCTO NO TENIA "GRABADOS"	487	CONFIRMADO	PEN	1	2026	08	8	3	73	\N	4
25	2026-06-02 11:49:49.40787	ENTRADA	01	0001318162		206	CONFIRMADO	PEN	1	FA26	02	4	3	17	/uploads/comprobantes/1780418989349-323238827.pdf	4
26	2026-06-02 11:56:30.335743	SALIDA	13	0000000020	ESCRITORIO PARA EL AREA DE LOGISTICA	522	CONFIRMADO	PEN	1	2026	08	4	3	17	\N	4
27	2026-06-03 09:39:48.342145	SALIDA	00	0000001001	3/06/2026	532	CONFIRMADO	PEN	1	2026	08	4	3	8	\N	4
28	2026-06-03 11:06:38.808902	SALIDA	13	0000000003	Asignación de equipos para operaciones de marketing	507	CONFIRMADO	PEN	1	2026	08	3	3	78	/uploads/comprobantes/1780502798540-166493543.pdf	4
29	2026-06-05 14:06:04.893113	SALIDA	13	0000000023		484	CONFIRMADO	PEN	1	2026	08	4	3	7	/uploads/comprobantes/1780686364715-936549367.pdf	4
30	2026-06-08 15:07:23.052095	SALIDA	13	0000000002	OFICINA MOQUEGUA	503	CONFIRMADO	PEN	1	2026	08	10	7	8	/uploads/comprobantes/1780949242987-901063941.pdf	4
31	2026-06-09 09:30:47.101967	SALIDA	00	0000001001		532	CONFIRMADO	PEN	1	2026	08	4	3	8	\N	4
32	2026-06-09 09:32:47.399942	SALIDA	00	0000001001	Se saco un paquete de 4 del almacén, el paquete esta en oficina de logística	532	CONFIRMADO	PEN	1	2026	08	4	3	8	\N	4
33	2026-06-09 11:26:22.254874	SALIDA	00	0000001005	AREA DE COBRANZAS (SALIDA 9/6/2026)	525	CONFIRMADO	PEN	1	2026	08	10	3	7	\N	4
34	2026-06-09 16:15:14.837404	SALIDA	00	0000001003	9/6/2026	494	CONFIRMADO	PEN	1	2026	08	10	3	7	\N	4
35	2026-06-11 15:16:23.877952	ENTRADA	01	0000015485	COMPRA 11/6/2026 	260	CONFIRMADO	PEN	1	f001	02	2	2	2	/uploads/comprobantes/1781208983117-495252930.pdf	4
36	2026-06-11 15:30:31.307364	ENTRADA	01	0000003177	COMPRA 11/06/2026	355	CONFIRMADO	PEN	1	e001	02	2	2	2	/uploads/comprobantes/1781209831038-161670673.pdf	4
37	2026-06-11 16:44:45.899534	SALIDA	13	0000000002	Se envio a la oficina de moquegua	503	CONFIRMADO	PEN	1	2026	08	10	7	8	\N	4
38	2026-06-11 17:21:46.487232	SALIDA	13	0000000018	Completando el requerimiento 18	522	CONFIRMADO	PEN	1	2026	08	4	3	8	/uploads/comprobantes/1781216506425-894837618.pdf	4
39	2026-06-15 16:44:16.1001	SALIDA	00	0000001006	15/06/2026	481	CONFIRMADO	PEN	1	2026	08	11	3	90	\N	4
40	2026-06-16 10:37:31.963016	SALIDA	13	0000000024	PARA EL AREA DE INFORMATICA	484	CONFIRMADO	PEN	1	2026	08	4	3	7	/uploads/comprobantes/1781624251688-585393135.pdf	4
41	2026-06-16 15:55:57.86327	ENTRADA	00	00APERTURA	APERTURA ALMACEN INFORMATICA	535	CONFIRMADO	PEN	1	2026	07	2	2	167	\N	4
46	2026-06-17 10:01:47.345276	SALIDA	00	0000001008	TINTAS PARCIALMENTE USADAS, PREVIAMENTE YA ASIGNADAS AL AREA DE RRHH	484	CONFIRMADO	PEN	1	2026	08	4	3	18	\N	4
47	2026-06-17 11:20:09.905713	ENTRADA	01	0000000264	MUEBLE PARA OFICINA PUNTA DE BOMBÓN	308	CONFIRMADO	PEN	1	E001	02	10	5	17	/uploads/comprobantes/1781713209747-119440164.pdf	4
49	2026-06-17 12:29:27.437251	ENTRADA	01	0000160886	COMPRA 15/06/26 PARA ALMACEN	84	CONFIRMADO	PEN	1	F002	02	2	2	2	/uploads/comprobantes/1781717367340-274624406.pdf	4
50	2026-06-17 17:37:09.643383	ENTRADA	01	0000029547	COMPRA 17/06/26	419	CONFIRMADO	PEN	1	F384	02	2	2	2	/uploads/comprobantes/1781735829567-929467034.pdf	4
51	2026-06-18 09:40:48.349789	SALIDA	13	0000000001	REQ 1 - 4/6/26 GABRIELA DURAND - SE LE ATENDIO 2 PAQUETES DE HOJAS BOND ANTERIORMENTE	537	CONFIRMADO	PEN	1	2026	08	8	3	54	/uploads/comprobantes/1781793648254-137650558.pdf	4
52	2026-06-18 15:01:19.982997	ENTRADA	01	0000029446	COMPRA PARA UTILES DE ESCRITORIO EN ALMACEN 16/06/26 (REQUERIMIENTO 03 - LOGISTICA)	419	CONFIRMADO	PEN	1	f384	02	2	2	2	/uploads/comprobantes/1781812879923-495439739.pdf	4
53	2026-06-18 15:16:42.955646	ENTRADA	01	0000029447	COMPRA 16/06/26 UTILES DE ESCRITORIO PARA ALMACEN (REQUERIMIENTO 03-LOGISTICA) 	419	CONFIRMADO	PEN	1	F384	02	2	2	2	/uploads/comprobantes/1781813802895-461067988.pdf	4
54	2026-06-18 15:28:05.767369	SALIDA	13	0000000002	REQUERIMIENTO 02 - AREA COMERCIAL	\N	CONFIRMADO	PEN	1	2026	08	8	3	54	/uploads/comprobantes/1781814485579-424881782.pdf	4
55	2026-06-18 16:03:30.948767	ENTRADA	01	0000025577	SELLO AUTOMATICO PARA PAUL DE REQUERIMIENTO 24 DEL ÁREA PROYECTOS	181	CONFIRMADO	PEN	1	F001	02	11	3	90	/uploads/comprobantes/1781816610863-275584090.pdf	4
56	2026-06-18 16:38:53.0911	SALIDA	13	0000000024	REQUERIMIENTO 24; PROYECTOS - SOLO SE ESTA ATENDIENDO 1 TINTA PARA PLOTER NEGRO 712	499	CONFIRMADO	PEN	1	2026	08	11	3	90	/uploads/comprobantes/1781818733015-196943571.pdf	4
57	2026-06-19 10:19:42.701687	SALIDA	00	0000001010	ENTREGA DE AMBOS ACTIVOS CON CARGO DE ENTREGA	507	CONFIRMADO	PEN	1	2026	08	3	3	78	\N	4
58	2026-06-19 14:50:07.03026	SALIDA	00	0000001002	ESPONJA PARA ROSSMERY	532	CONFIRMADO	PEN	1	2026	08	4	3	8	\N	4
59	2026-06-19 15:51:08.768395	SALIDA	13	0000000025	REQUERIMIENTO N°25 - MICAELA 	484	CONFIRMADO	PEN	1	2026	08	4	3	7	/uploads/comprobantes/1781902268707-97958230.pdf	4
48	2026-06-17 11:41:21.7042	SALIDA	00	0000001009	MUEBLE OFICINA PUNTA DE BOMBÓN	530	SOLICITUD_ANULACION	PEN	1	2026	08	10	5	17	\N	4
60	2026-06-20 09:29:03.569753	ENTRADA	01	0000000516	LA COMPRA SE REALIZO CON LA DESCRIPCIÓN "CAJAS CON VASOS";  100 U DE "CAJAS CON VASOS" = 4420 SOLES; (REQ 108 MKT)	36	CONFIRMADO	PEN	1	e001	02	3	3	73	/uploads/comprobantes/1781965743512-799817354.pdf	4
61	2026-06-20 09:41:07.375905	SALIDA	00	0000001004	SALIDA SIN REQ	498	CONFIRMADO	PEN	1	2026	08	8	3	59	\N	4
62	2026-06-20 12:52:36.185487	SALIDA	00	0000001003	20/06/2026	494	CONFIRMADO	PEN	1	2026	08	10	3	7	\N	4
63	2026-06-22 16:17:54.92551	SALIDA	13	0000000016	REQUERIMIENTO 25 	522	SOLICITUD_ANULACION	PEN	1	2026	08	4	3	7	\N	4
64	2026-06-24 11:11:36.408911	SALIDA	13	0000000027	COMPLETANDO EL REQUERIMIENTO N°27 DE BRANDON - FALTANTE EN LA CAJA	531	CONFIRMADO	PEN	1	2026	08	7	3	7	\N	4
65	2026-06-24 12:04:01.552726	SALIDA	13	0000000004	REQ - 26 - OFICINA LOGÍSTICA	535	CONFIRMADO	PEN	1	2026	08	2	3	7	/uploads/comprobantes/1782320641473-467648148.pdf	4
66	2026-06-26 10:58:09.253166	SALIDA	13	0000000026	REQUERIMIENTO UTILES DE ESCRITORIO - SISTEMAS	484	CONFIRMADO	PEN	1	2026	08	4	3	7	/uploads/comprobantes/1782489489171-626263385.pdf	4
67	2026-06-26 15:32:02.41894	SALIDA	13	0000000001	REQ-1-LEGAL	489	CONFIRMADO	PEN	1	2026	08	6	3	32	/uploads/comprobantes/1782505922229-740732758.pdf	4
68	2026-06-26 16:48:27.790414	ENTRADA	00	00APERTURA	INGRESO  DE MODULO DE PALMA EN ALMACEN	535	CONFIRMADO	PEN	1	2026	07	3	3	76	\N	4
69	2026-06-26 16:50:50.663761	SALIDA	00	0000001002	SALIDA 26/06/2026	487	CONFIRMADO	PEN	1	2026	08	8	3	162	\N	4
70	2026-06-30 15:50:48.233826	ENTRADA	00	0000001002	ENTREGA EL 30/6/26	487	CONFIRMADO	PEN	1	2026	07	8	3	162	\N	4
71	2026-06-30 18:09:58.93312	SALIDA	00	0000001000	PARA PEGAR EL MÓDULO DE PALMA EN EL MALL	516	CONFIRMADO	PEN	1	2026	08	5	3	163	\N	4
72	2026-07-01 09:26:40.910804	SALIDA	00	0000001001	Entregado el 26/06/26	532	CONFIRMADO	PEN	1	2026	08	4	3	8	\N	4
73	2026-07-01 11:32:12.245114	ENTRADA	00	00APERTURA	1/7/2026	535	CONFIRMADO	PEN	1	2026	07	2	2	8	\N	4
74	2026-07-01 11:40:53.661071	SALIDA	13	0000000007	REQ 2026-7	488	CONFIRMADO	PEN	1	2026	08	10	3	8	/uploads/comprobantes/1782924053288-853711156.pdf	4
75	2026-07-01 11:52:06.472716	SALIDA	00	0000001011	1/7/26	519	CONFIRMADO	PEN	1	2026	08	2	3	7	\N	4
76	2026-07-01 11:54:15.498982	SALIDA	01	0000001012		537	CONFIRMADO	PEN	1	2026	08	8	3	7	\N	4
77	2026-07-01 14:26:09.155978	ENTRADA	01	0000010225	MANTENIMIENTO DE PUERTA BAÑO	538	CONFIRMADO	PEN	1	F001	02	10	3	14	/uploads/comprobantes/1782933969044-970426609.pdf	4
78	2026-07-01 14:46:00.982824	ENTRADA	01	0000002041	COPA DORADA PARA EL STAND MALL	540	CONFIRMADO	PEN	1	F001	02	8	3	162	/uploads/comprobantes/1782935160905-52529336.pdf	4
79	2026-07-01 14:54:48.335631	ENTRADA	01	0000004218	OFICINA PUNTA DE BOMBON, DAÑO DE MAYOLICAS	261	CONFIRMADO	PEN	1	FI01	02	10	3	22	/uploads/comprobantes/1782935688063-268933226.pdf	4
80	2026-07-01 15:11:13.817668	ENTRADA	01	0000000546	MANTENIMIENTO DE TUBERIAS  EN MOQUEGUA	541	CONFIRMADO	PEN	1	E001	02	11	7	160	/uploads/comprobantes/1782936673607-481936499.pdf	4
81	2026-07-02 09:25:25.786076	ENTRADA	01	0000008043	MANTENIMIENTO DE HAMACAS	542	CONFIRMADO	PEN	1	E001	02	5	3	26	/uploads/comprobantes/1783002325598-982285113.pdf	4
82	2026-07-02 09:38:47.417464	ENTRADA	01	0000004201	MANTENIMIENTO PUNTA DE BOMBON	261	CONFIRMADO	PEN	1	FI01	02	10	3	22	/uploads/comprobantes/1783003127331-778104245.pdf	4
83	2026-07-02 09:56:51.619171	ENTRADA	01	0000027998	MANTENIMIENTO DE HAMACAS	70	CONFIRMADO	PEN	1	FF01	02	8	3	26	/uploads/comprobantes/1783004211544-800793997.pdf	4
84	2026-07-02 10:17:17.408256	ENTRADA	01	0000000970	MANTENIMIENTO OFICINA MOQUEGUA	543	CONFIRMADO	PEN	1	F001	02	10	3	23	/uploads/comprobantes/1783005437330-59554957.pdf	4
85	2026-07-02 10:28:09.629164	ENTRADA	01	0000000167	SILLA PARA ASISTENTE LEGAL	99	CONFIRMADO	PEN	1	FF01	02	6	3	17	/uploads/comprobantes/1783006089536-371076285.pdf	4
86	2026-07-02 10:41:13.990228	ENTRADA	01	0000000605	MANTENIMIENTO DE ATRIL	544	CONFIRMADO	PEN	1	F003	02	3	3	26	/uploads/comprobantes/1783006873924-659555824.pdf	4
87	2026-07-02 10:47:58.756248	ENTRADA	01	0000040941	MANTENIMIENTO DE ATRIL	545	CONFIRMADO	PEN	1	F001	02	3	3	26	/uploads/comprobantes/1783007278680-193498011.pdf	4
88	2026-07-02 10:57:10.291035	ENTRADA	01	0000000216	MANTENIMIENTO DE OFICINA MOQUEGUA	546	CONFIRMADO	PEN	1	F001	02	10	3	23	/uploads/comprobantes/1783007830216-282479135.pdf	4
89	2026-07-02 13:13:42.418208	ENTRADA	01	0000000929	REQUERIMIENTO PAUL	547	CONFIRMADO	PEN	1	ff01	02	11	5	96	/uploads/comprobantes/1783016022355-920200673.pdf	4
90	2026-07-02 13:19:37.658652	ENTRADA	01	0000000928	REQUERIMIENTO PAUL	547	CONFIRMADO	PEN	1	FF01	02	11	5	96	/uploads/comprobantes/1783016377585-76448496.pdf	4
91	2026-07-03 10:27:44.194865	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
92	2026-07-03 10:34:51.389806	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
93	2026-07-03 10:46:05.341094	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
94	2026-07-03 10:55:49.956572	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
95	2026-07-03 11:03:18.481862	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
96	2026-07-03 11:20:21.96392	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
97	2026-07-03 11:31:21.37007	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
98	2026-07-03 11:41:32.82707	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
99	2026-07-03 11:45:46.25708	ENTRADA	00	0000GRECIA		535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
100	2026-07-03 14:42:01.120608	ENTRADA	01	0000000581	COMPRAS REALIZADAS PARA CLUB HOUSE PROYECTO PUERTO MADERO P. DE BOMBON 	548	CONFIRMADO	PEN	1	F067	02	11	5	143	/uploads/comprobantes/1783107721024-221679763.pdf	4
101	2026-07-03 14:51:29.57401	ENTRADA	01	0000049276	COMPRAS REALIZADAS PARA CLUB HOUSE PROYECTO PUERTO MADERO P. DE BOMBON 	424	CONFIRMADO	PEN	1	F721	02	11	5	143	/uploads/comprobantes/1783108289478-132022614.pdf	4
102	2026-07-03 15:00:13.214196	ENTRADA	01	0000049275	MATERIALES PARA CLUB HOUSE PUERTO MADERO	424	CONFIRMADO	PEN	1	F721	02	11	5	143	/uploads/comprobantes/1783108812994-121805552.pdf	4
103	2026-07-03 15:38:05.590967	SALIDA	00	0000001000	MASILLA PARA PUERTA DE BAÑO	516	CONFIRMADO	PEN	1	2026	08	5	3	14	\N	4
104	2026-07-03 15:39:37.451765	SALIDA	00	0000001002	COPA DORADA PARA EL STAND DE MALL	487	CONFIRMADO	PEN	1	2026	08	8	3	162	\N	4
105	2026-07-03 15:47:00.607626	SALIDA	00	0000001000	PARA MANTENIMIENTO DE HAMACAS	516	CONFIRMADO	PEN	1	2026	08	5	5	63	\N	4
106	2026-07-03 15:49:37.301857	SALIDA	00	0000001000	MANTENIMIENTO DEL ATRIL	516	CONFIRMADO	PEN	1	2026	08	5	3	83	\N	4
107	2026-07-03 15:54:58.01452	SALIDA	00	0000001013	SILLA ASISTENTE LEGAL	524	CONFIRMADO	PEN	1	2026	08	6	3	35	\N	4
108	2026-07-03 16:00:59.328755	SALIDA	00	0000001011	MANTENIMIENTO OFICINA PUNTA DE BOMBON	519	CONFIRMADO	PEN	1	2026	08	10	3	22	\N	4
109	2026-07-03 16:07:05.85984	SALIDA	00	0000001011	MANTENIMIENTO DE OFICINA MOQUEGUA- JONATHAN	519	CONFIRMADO	PEN	1	2026	08	10	3	23	\N	4
110	2026-07-03 16:13:27.729641	SALIDA	00	0000001006	MANTENIMIENTO DE ILLARY- TUBERIAS	481	CONFIRMADO	PEN	1	2026	08	11	7	160	\N	4
111	2026-07-03 16:48:55.752729	SALIDA	00	0000001006	PROYECTO PUERTO MADERO	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
112	2026-07-03 17:03:40.296913	ENTRADA	01	0000010097	MANTENIMIENTO PROYECTO MADERO	538	CONFIRMADO	PEN	1	F001	02	11	5	156	\N	4
113	2026-07-03 17:11:03.753714	SALIDA	01	0000001006	Materiales para mantenimiento de infraestructura en Puerto Madero	481	CONFIRMADO	PEN	1	2026	08	11	5	156	/uploads/comprobantes/1783116663556-843600250.pdf	4
114	2026-07-04 09:26:19.589764	SALIDA	00	0000001014	PARLANTE PRESTADO PARA BRIGHTON	483	CONFIRMADO	PEN	1	2026	08	3	3	81	\N	4
115	2026-07-04 10:50:33.434221	SALIDA	00	0000001011	PLASTICO FILM PARA BIENES TRAIDOS DE BOMBON Y PILAS PARA RECARGABLES PARA ABASTECIMIENTO DE OTRAS AREAS.	519	CONFIRMADO	PEN	1	2026	08	2	3	26	\N	4
116	2026-07-04 10:52:32.534058	ENTRADA	00	0000GRECIA	TRAIDO DE GRECIA	535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
117	2026-07-08 11:54:52.7645	SALIDA	13	0000000029	REQUERIMIENTO 29 - CONTABILIDAD	531	CONFIRMADO	PEN	1	2026	08	7	3	13	/uploads/comprobantes/1783529692643-117458194.pdf	4
118	2026-07-08 14:24:56.513157	ENTRADA	00	00APERTURA	TRAIDOS DE BRIGHTON	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
119	2026-07-08 14:31:23.949436	ENTRADA	01	0000003997	PARA GUIRNALDAS CON FOCOS DE DECORACION	550	CONFIRMADO	PEN	1	E001	02	10	3	26	/uploads/comprobantes/1783539083681-456481757.pdf	4
120	2026-07-08 14:41:49.022042	SALIDA	00	0000001015	GUIRNALDAS PARA ANIVERSARIO	509	CONFIRMADO	PEN	1	2026	08	4	3	26	\N	4
121	2026-07-08 16:48:44.916612	SALIDA	00	0000001016	ASIGNADO A BRYAN	536	CONFIRMADO	PEN	1	2026	08	12	3	9	\N	4
122	2026-07-08 17:20:22.740254	SALIDA	00	0000001013	TINTA AMARILLA ASIGNADA A LEGAL	524	CONFIRMADO	PEN	1	2026	08	6	3	40	\N	4
123	2026-07-08 17:25:51.630641	SALIDA	00	0000001010		507	CONFIRMADO	PEN	1	2026	08	3	3	3	\N	4
124	2026-07-08 17:49:51.297195	SALIDA	00	0000001016		536	CONFIRMADO	PEN	1	2026	08	12	3	9	\N	4
125	2026-07-10 10:05:16.417177	ENTRADA	01	0000008616	COMPRA HECHA PARA COMERCIAL- OBSEGQUIOS	333	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1783695916130-70733068.pdf	4
126	2026-07-10 10:09:05.644842	ENTRADA	01	0000162739	PIZARRAS PARA COMERCIAL -REQ ESTRELLA	84	CONFIRMADO	PEN	1	f002	02	2	2	2	/uploads/comprobantes/1783696145559-658196373.pdf	4
127	2026-07-10 10:11:07.445334	ENTRADA	01	0000217484	PIZARRAS DE CORCHO PARA EL AREA COMERCIAL- REQ ESTRELLA	84	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1783696267335-796439343.pdf	4
128	2026-07-10 10:24:19.615017	ENTRADA	01	0000162738	COMPRA PARA RRHH- REQ MICAELA	84	CONFIRMADO	PEN	1	F002	02	2	2	2	/uploads/comprobantes/1783697059426-693614819.pdf	4
129	2026-07-10 10:25:57.156469	ENTRADA	01	0000005152	COMPRA PARA INFORMATICA	551	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1783697157092-512713429.pdf	4
130	2026-07-10 10:27:39.019787	ENTRADA	01	0000014657	COMPRA DE INFORMATICA- TONER PARA COMERCIAL	549	CONFIRMADO	PEN	1	F013	02	2	2	2	/uploads/comprobantes/1783697258947-349636366.pdf	4
131	2026-07-10 11:37:53.056164	ENTRADA	01	0000001381	PROYECTO CLUB HOUSE	552	CONFIRMADO	PEN	1	E001	02	2	2	2	/uploads/comprobantes/1783701472992-418942920.pdf	4
132	2026-07-10 12:10:53.14365	SALIDA	13	0000000029	REQ 29 2026 PAUL - PEGAMENTOS CHEMAYOLIC BLANCO FLEXIBLE	481	CONFIRMADO	PEN	1	2026	08	11	5	143	/uploads/comprobantes/1783703453075-806812224.pdf	4
133	2026-07-10 12:22:22.656834	SALIDA	13	0000000001	REQ 1 - BRYAN - TONER AREA COMERCIAL	536	CONFIRMADO	PEN	1	2026	08	8	3	63	/uploads/comprobantes/1783704142496-668484695.pdf	4
134	2026-07-10 12:27:07.170637	SALIDA	13	0000000031	PIZARRAS AREA COMERCIAL - REQ 31 - ESTRELLA	522	CONFIRMADO	PEN	1	2026	08	4	3	54	/uploads/comprobantes/1783704427075-565360422.pdf	4
135	2026-07-10 12:29:49.596766	SALIDA	13	0000000029	REQ 29 - MICAELA - RRHH	484	CONFIRMADO	PEN	1	2026	08	4	3	18	/uploads/comprobantes/1783704589509-709370798.pdf	4
136	2026-07-10 12:34:22.632213	SALIDA	13	0000000010	REQ 10 - SANDRA 	494	CONFIRMADO	PEN	1	2026	08	10	3	7	/uploads/comprobantes/1783704862555-20977870.pdf	4
137	2026-07-10 12:35:59.587393	SALIDA	00		10/7/2026 4 ROLLOS PARA BAÑOS	522	CONFIRMADO	PEN	1	2026	08	4	3	8	\N	4
138	2026-07-10 12:56:23.356868	SALIDA	00	0000001016	RJ45 BRINDADOS A BRYAN 8/7/2026	536	CONFIRMADO	PEN	1	2026	08	12	3	25	\N	4
139	2026-07-10 12:58:26.425952	SALIDA	00	0000001002	TROFEOS DE OBSEQUIO PARA CLIENTES	487	CONFIRMADO	PEN	1	2026	08	8	3	59	\N	4
140	2026-07-13 10:29:53.605484	ENTRADA	00	0000001015	DEVOLUCIÓN LIZ MACEDO - 13/07/26	509	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
141	2026-07-13 11:49:41.999068	SALIDA	13	0000000030	REQ 30 - ESTRELLA RAMOS	522	CONFIRMADO	PEN	1	2026	08	4	3	7	/uploads/comprobantes/1783961381934-934965719.pdf	4
142	2026-07-13 17:09:51.670357	ENTRADA	01	0000000844	MANTENIMIENTO BAÑO DE HOMBRES	553	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
143	2026-07-13 17:12:06.660939	SALIDA	01	0000001000	MANTENIMIENTO BAÑO DE HOMBRES	516	CONFIRMADO	PEN	1	2026	08	5	3	14	\N	4
144	2026-07-14 09:31:02.770507	SALIDA	01	0000000001	REQ 2/7/2026 VASOS PARA CLIENTES EN MARKETING PARA COMERCIAL	507	CONFIRMADO	PEN	1	2026	08	3	3	59	/uploads/comprobantes/1784039462692-660406877.pdf	4
145	2026-07-16 11:04:43.20636	ENTRADA	00	0000001015	RETORNO 15/07/2026	509	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
146	2026-07-16 13:10:17.251367	ENTRADA	01	0000002500	PILAS PARA TACHO DE SALA Y PILAS RECARGABLES PARA ÁREAS.	374	CONFIRMADO	PEN	1	FFGM	02	2	2	2	/uploads/comprobantes/1784225417185-158548509.pdf	4
147	2026-07-16 13:18:05.31164	SALIDA	00	0000001003	PILAS PARA TACHO DE LA SALA	494	CONFIRMADO	PEN	1	2026	08	10	3	14	\N	4
148	2026-07-17 17:50:44.609762	SALIDA	13	0000000002	REQ 2 - DELFOR - LEGAL	489	CONFIRMADO	PEN	1	2026	08	6	3	32	/uploads/comprobantes/1784328644422-673537502.pdf	4
149	2026-07-18 10:40:07.230411	ENTRADA	01	0000024166	CORTADORA -REQ 31 PROYECTOS	554	CONFIRMADO	PEN	1	FF01	02	2	2	2	/uploads/comprobantes/1784389207046-969239156.pdf	4
150	2026-07-18 10:48:10.87587	SALIDA	13	0000000032	REQ 32 - CLUB HOUSE - PROYECTOS	481	CONFIRMADO	PEN	1	2026	08	11	5	143	/uploads/comprobantes/1784389690817-213847039.pdf	4
151	2026-07-18 12:33:13.687524	ENTRADA	01	0000026131	SELLO GOMA PARA RRHH -REQ  32	181	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1784395993622-311060959.pdf	4
152	2026-07-18 12:42:37.540618	SALIDA	13	0000000032	SELLO CON GOMA -REQ 32 - MICAELA	484	CONFIRMADO	PEN	1	2026	08	4	3	18	/uploads/comprobantes/1784396557457-467016640.pdf	4
153	2026-07-20 09:39:51.585902	ENTRADA	00	00APERTURA	UTILES PUNTA DE BOMBON	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
154	2026-07-20 18:00:26.862294	ENTRADA	00	00APERTURA	BOLSAS P.BOMBON Y DEVOLUCIÓN MARKETING	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
155	2026-07-21 12:45:31.700606	ENTRADA	00	00APERTURA	DEVOLUCIÓN PUNTA DE BOMBÓN	535	CONFIRMADO	PEN	1	2026	07	2	2	2	/uploads/comprobantes/1784655931621-450296703.pdf	4
156	2026-07-22 11:03:13.503617	ENTRADA	00	00APERTURA	ALMACEN SECUNDARIO	535	CONFIRMADO	PEN	1	2026	07	2	2	165	\N	4
157	2026-07-27 17:55:56.638414	SALIDA	00	0000001007	FIA - BRIGHTON - 3 ESTRUCTURAS Y 3 TABLAS DE 1.12 DE ANCHO- FIRMA ROSSELYN	534	CONFIRMADO	PEN	1	2026	08	8	3	162	\N	4
158	2026-07-30 10:29:30.881522	ENTRADA	00	00APERTURA	DEVOLUCIÓN 27/07/2026	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
159	2026-07-30 11:56:56.878	ENTRADA	01	0000013248	SPRAY PARA PORTAGLOBOS	229	CONFIRMADO	PEN	1	FF01	02	2	2	2	/uploads/comprobantes/1785430616804-780032088.pdf	4
160	2026-07-30 12:47:35.508385	ENTRADA	01	0000002089	LA COMPRA INCLUYE GARANTÍA EXTENDIDA PARA LA SOPLADORA	374	CONFIRMADO	PEN	1	ffgb	02	2	2	2	/uploads/comprobantes/1785433655309-91295493.pdf	4
161	2026-07-30 13:08:00.591932	SALIDA	13	0000000011	REQ 11 - SANDRA	494	CONFIRMADO	PEN	1	2026	08	10	3	14	/uploads/comprobantes/1785434880411-753950780.pdf	4
162	2026-07-30 14:35:20.177289	SALIDA	00	0000001000	MANTENIMIENTO DE PORTAGLOBOS	516	CONFIRMADO	PEN	1	2026	08	3	3	83	\N	4
163	2026-07-30 15:06:32.61964	ENTRADA	00	0000001017	DEVOLUCIÓN	535	CONFIRMADO	PEN	1	2026	07	2	3	2	\N	4
164	2026-08-03 13:08:27.783722	SALIDA	00	0000001018	CASCOS PARA LIZ-LUCERO-PATRICK	506	CONFIRMADO	PEN	1	2026	08	3	3	83	\N	4
165	2026-08-03 17:17:12.219082	ENTRADA	01	0000013284	COMPRA DE CINTAS PARA DESMONTAJE MALL	229	CONFIRMADO	PEN	1	FF01	02	2	2	2	/uploads/comprobantes/1785795432138-441699409.pdf	4
166	2026-08-05 10:16:28.299049	ENTRADA	01	0000000126	Microcementos REQ 029 - PROYECTOS	555	CONFIRMADO	PEN	1	e001	02	2	3	2	/uploads/comprobantes/1785942988239-206193949.pdf	4
167	2026-08-10 12:30:59.193657	SALIDA	13	0000000001	SE INCLUYE QUITASARRO - REQ - FERNANDO MACHACA - 1	494	CONFIRMADO	PEN	1	2026	08	10	5	8	\N	4
168	2026-08-10 14:54:04.550615	SALIDA	00	0000001002	UTILES DE LIMPIEZA - FIA	487	CONFIRMADO	PEN	1	2026	08	8	3	162	\N	4
169	2026-08-10 15:37:47.418842	ENTRADA	00	0000001016	HOJA DE RUTA BRYAN	536	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
170	2026-08-10 16:02:36.757346	SALIDA	13	0000001018	REQ 30 - CONTABILIDAD - KEYLA	511	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
171	2026-08-11 10:05:10.952065	SALIDA	13	0000000008	REQUERIMIENTO LILIANA - 2026-8	556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
172	2026-08-12 12:40:20.528335	SALIDA	00	0000001019		556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
173	2026-08-12 12:44:13.014592	SALIDA	00	0000001012	12/8/2026-REPOSICION DE 2 PQT DE CONTABILIDAD	537	CONFIRMADO	PEN	1	2026	08	8	3	54	\N	4
174	2026-08-14 11:01:37.414461	SALIDA	00	0000001020	SALIDA 14/08/2026 - BARBARA	506	CONFIRMADO	PEN	1	2026	08	3	3	3	\N	4
175	2026-08-20 13:17:09.600883	ENTRADA	01	0000019986	PARA PILETA	559	CONFIRMADO	PEN	1	F010	02	2	2	2	\N	4
176	2026-08-20 13:18:49.977855	ENTRADA	01	0000006236		558	CONFIRMADO	PEN	1	F003	02	2	2	2	\N	4
177	2026-08-20 13:20:39.680864	ENTRADA	01	0000001970		174	CONFIRMADO	PEN	1	E001	02	2	2	2	\N	4
178	2026-08-20 13:22:19.891325	ENTRADA	01	0000004113		428	CONFIRMADO	PEN	1	F101	02	2	2	2	\N	4
179	2026-08-20 13:24:20.634957	ENTRADA	01	0000001627		557	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
180	2026-08-21 10:27:28.253496	SALIDA	00	0000001021		560	CONFIRMADO	PEN	1	2026	08	12	3	9	\N	4
181	2026-08-21 11:18:36.548188	ENTRADA	01	0000002807	COMPRA DE SOGA EN METROS	561	CONFIRMADO	PEN	1	e001	02	2	2	2	\N	4
182	2026-08-21 11:20:31.333759	ENTRADA	01	0000001707		562	CONFIRMADO	PEN	1	E001	02	2	2	2	\N	4
183	2026-08-21 11:23:39.853073	ENTRADA	01	0000000296		563	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
184	2026-08-21 11:51:39.191539	ENTRADA	01	0000031178	CLUB HOUSE	548	CONFIRMADO	PEN	1	F027	02	2	2	2	/uploads/comprobantes/1787331099011-318374006.pdf	4
185	2026-08-21 12:28:32.777557	ENTRADA	01	0000008176	CLUB HOUSE - PENDIENTE 1 FRAGUA JADE POR ENTREGAR DE SODIMAC	424	CONFIRMADO	PEN	1	F502	02	2	2	2	/uploads/comprobantes/1787333312652-724411238.pdf	4
186	2026-08-21 12:32:16.969807	ENTRADA	01	0000008177	CLUB HOUSE	424	CONFIRMADO	PEN	1	f502	02	2	2	2	/uploads/comprobantes/1787333536839-566985545.pdf	4
187	2026-08-25 11:57:14.637503	SALIDA	00	0000001000	MANTENIMIENTO DE MAQUETAS	516	CONFIRMADO	PEN	1	2026	08	5	3	14	\N	4
188	2026-08-25 12:24:08.100143	SALIDA	00	0000001011	CINTA DE EMBALAJE PARA LOGÍSTICA	519	CONFIRMADO	PEN	1	2026	08	2	3	7	\N	4
189	2026-08-25 12:44:52.941503	SALIDA	13	0000000034	PROYECTOS REQ 34	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
190	2026-08-25 15:34:05.049595	SALIDA	13	0000000030	REQ 30-2026	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
191	2026-08-25 15:36:30.284941	SALIDA	13	0000000029	REQ 29 -2026	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
192	2026-08-25 15:42:52.896063	SALIDA	00	0000001000	MANTENIMIENTO DE PILETA	516	CONFIRMADO	PEN	1	2026	08	5	3	26	\N	4
193	2026-08-26 10:06:35.897418	ENTRADA	01	0000015947	ABASTECIMIENTO DE PH PARA LIMPIEZA	260	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1787756795533-550891148.pdf	4
194	2026-08-26 11:56:41.263744	ENTRADA	01	0000005654	BATERÍA PARA AMOLADORA BOSCH	564	CONFIRMADO	PEN	1	E001	02	2	2	2	\N	4
195	2026-08-26 12:03:53.882686	ENTRADA	01	0000003274		355	CONFIRMADO	PEN	1	E001	02	2	2	2	\N	4
196	2026-08-26 12:14:19.567912	ENTRADA	01	0000007841		379	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
197	2026-08-26 12:18:08.421302	ENTRADA	01	0000008268	FOCO PARA AREA DE COBRANZAS	542	CONFIRMADO	PEN	1	E001	02	2	2	2	\N	4
198	2026-08-27 16:35:40.483524	ENTRADA	01	0000066403		565	CONFIRMADO	PEN	1	FQQ2	02	2	3	2	/uploads/comprobantes/1787866540189-648785449.pdf	4
199	2026-08-27 16:37:18.146614	ENTRADA	01	0000002970	REQ 30 - PROYECTOS\n	189	CONFIRMADO	PEN	1	F001	02	2	3	2	/uploads/comprobantes/1787866638013-539621733.pdf	4
200	2026-08-27 16:38:52.323626	ENTRADA	01	0001503202	REQ 29 - PROYECTOS	206	CONFIRMADO	PEN	1	FA26	02	2	3	2	/uploads/comprobantes/1787866732191-791063297.pdf	4
201	2026-08-27 16:40:52.739794	ENTRADA	01	0000001713	REQ 34 - PROYECTOS\n	562	CONFIRMADO	PEN	1	E001	02	2	2	2	/uploads/comprobantes/1787866852060-184380941.pdf	4
202	2026-08-28 15:50:03.103457	ENTRADA	01	0000038214	REQ 29 - PROYECTOS	424	CONFIRMADO	PEN	1	F723	02	2	2	2	/uploads/comprobantes/1787950203015-162316673.pdf	4
203	2026-08-28 16:45:15.173387	ENTRADA	01	0001515111		206	CONFIRMADO	PEN	1	FA26	02	2	2	2	/uploads/comprobantes/1787953515075-147002138.pdf	4
204	2026-09-01 16:16:59.061373	SALIDA	13	0000000003	REQ 3 - 25/06/2026	489	CONFIRMADO	PEN	1	2026	08	6	3	32	/uploads/comprobantes/1788297418879-70358405.pdf	4
205	2026-09-04 13:04:35.820548	ENTRADA	01	0000007403	TINTAS CONTABILIDAD	199	CONFIRMADO	PEN	1	F001	02	2	3	2	/uploads/comprobantes/1788545075721-795932620.pdf	4
206	2026-09-04 13:08:23.983376	SALIDA	13	0000000001	TINTAS AREA CONTABLE	560	CONFIRMADO	PEN	1	2026	08	12	3	13	\N	4
207	2026-09-04 16:04:35.46034	ENTRADA	01	0000003302	UTILES DE LIMPIEZA - ALMACEN	355	CONFIRMADO	PEN	1	E001	02	2	2	8	/uploads/comprobantes/1788555875224-153207957.pdf	4
208	2026-09-04 16:26:04.364233	SALIDA	13	0000000009	REQUERIMIENTO 9 LILIANA ADMINISTRACIÓN	556	CONFIRMADO	PEN	1	2026	08	10	3	8	/uploads/comprobantes/1788557164286-210190965.pdf	4
209	2026-09-04 16:42:13.508646	ENTRADA	01	0000015415	TINTAS ASIGNADAS A RRHH	549	CONFIRMADO	PEN	1	F013	02	2	3	2	/uploads/comprobantes/1788558133410-623196310.pdf	4
210	2026-09-04 16:49:56.282402	SALIDA	13	0000000043	REQ 43 RRHH TINTAS ASIGNADAS	484	CONFIRMADO	PEN	1	2026	08	4	3	18	/uploads/comprobantes/1788558596161-612466361.pdf	4
211	2026-09-05 10:04:09.243614	ENTRADA	01	0000002631	COMPRA PROYECTOS- CLUB HOUSE	566	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1788620649069-409777530.pdf	4
212	2026-09-05 10:05:17.958769	ENTRADA	01	0000007708	COMPRA PROYECTOS- CLUB HOUSE	567	CONFIRMADO	PEN	1	f100	02	2	2	2	/uploads/comprobantes/1788620717681-931438965.pdf	4
213	2026-09-05 10:31:36.147422	ENTRADA	01	0000007709	REQ 42 - PROYECTOS - CLUB HOUSE	567	CONFIRMADO	PEN	1	F100	02	11	3	2	/uploads/comprobantes/1788622296035-84728786.pdf	4
214	2026-09-05 10:50:22.923851	SALIDA	13	0000000042	REQ 42 - PROYECTOS - CLUB HOUSE	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
215	2026-09-07 17:51:05.791248	SALIDA	00	0000001011		519	CONFIRMADO	PEN	1	2026	08	2	3	7	\N	4
216	2026-09-08 16:15:53.414374	SALIDA	13	0000000034	REQ 034 - PROYECTOS CLUB HOUSE	481	CONFIRMADO	PEN	1	2026	08	2	2	143	\N	4
217	2026-09-08 16:19:14.158175	SALIDA	13	0000000029	REQ 029 - PROYECTOS	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
218	2026-09-08 16:25:45.926948	SALIDA	00	0000001000	PILETA-LUCES PATIO PRINCIPAL	516	CONFIRMADO	PEN	1	2026	08	\N	\N	26	\N	4
219	2026-09-08 16:29:18.974475	SALIDA	00	0000001011	REGULARIZACION PAPEL HIGIENICO PARA CHICA DE LIMPIEZA	519	CONFIRMADO	PEN	1	2026	08	2	3	8	\N	4
220	2026-09-08 18:03:56.108233	SALIDA	00	0000001006		481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
221	2026-09-09 11:29:07.61809	SALIDA	00	0000001019	SALIDA MIERCOLES 9/9/2026	556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
222	2026-09-11 10:55:45.745719	SALIDA	13	0000000033	REQ 33 - CONTABILIDAD	568	CONFIRMADO	PEN	1	2026	08	7	3	13	/uploads/comprobantes/1789142145571-422030324.pdf	4
223	2026-09-11 17:16:59.861693	ENTRADA	00	0000001002	INGRESO-DEVOLUCION DEL MALL	487	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
224	2026-09-16 10:48:11.017118	SALIDA	13	0000000002	REQ 02 - AREA COMERCIAL - 12 SEPARADORES DE CARTULINA AMARILLOS	487	CONFIRMADO	PEN	1	2026	08	8	3	54	\N	4
225	2026-09-18 11:40:08.04564	SALIDA	13	0000000008	REQ 8 - AREA LEGAL	510	CONFIRMADO	PEN	1	2026	08	6	3	32	\N	4
226	2026-09-21 12:28:39.31398	SALIDA	00	0000001011	UTILES DE LIMPIEZA PARA PRE-ENTREGA DEL PROYECTO	519	CONFIRMADO	PEN	1	2026	08	2	5	8	\N	4
227	2026-09-21 12:30:28.468041	SALIDA	00	0000001019		556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
228	2026-09-22 15:42:06.592133	ENTRADA	01	0000015434	TINTAS PARA IMPRESORA PROYECTOS	549	CONFIRMADO	PEN	1	F013	02	11	3	86	\N	4
229	2026-09-22 16:14:25.92814	ENTRADA	01	0000077919		424	CONFIRMADO	PEN	1	f353	02	2	2	2	\N	4
230	2026-09-22 16:28:30.94217	ENTRADA	01	0000014354		134	CONFIRMADO	PEN	1	FQQ1	02	2	2	2	\N	4
231	2026-09-22 17:07:45.341792	ENTRADA	01	0000002994		189	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
232	2026-09-23 12:27:35.144698	SALIDA	13		REQ-JUDITH 22/9/2026	497	CONFIRMADO	PEN	1	2026	08	10	3	13	\N	4
233	2026-09-24 12:40:47.949826	ENTRADA	01	0000003480		570	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1790271647298-991908106.pdf	4
234	2026-09-24 12:42:44.774882	ENTRADA	01	0000007776		567	CONFIRMADO	PEN	1	F100	02	2	2	2	/uploads/comprobantes/1790271764425-354038484.pdf	4
235	2026-09-24 12:43:46.41866	ENTRADA	01	0000002841	130 metros	561	CONFIRMADO	PEN	1	e001	02	2	2	2	/uploads/comprobantes/1790271826223-536177180.pdf	4
236	2026-09-24 12:45:59.37356	ENTRADA	01	0000009531		206	CONFIRMADO	PEN	1	fp26	02	2	2	2	/uploads/comprobantes/1790271959013-728860427.pdf	4
237	2026-09-24 12:47:53.91602	ENTRADA	01	0000019402		571	CONFIRMADO	PEN	1	f001	02	2	2	2	/uploads/comprobantes/1790272073481-292640385.pdf	4
238	2026-09-24 12:50:12.687309	ENTRADA	01	0000004737		572	CONFIRMADO	PEN	1	f002	02	2	2	2	/uploads/comprobantes/1790272212346-657624763.pdf	4
239	2026-09-24 12:51:14.686168	ENTRADA	01	0000004520		261	CONFIRMADO	PEN	1	fi01	02	2	2	2	/uploads/comprobantes/1790272274256-462841818.pdf	4
240	2026-09-25 10:50:36.789061	ENTRADA	01	0000223405	SEPARADOR PARA CONTABILIDAD	84	CONFIRMADO	PEN	1	f001	02	2	3	2	/uploads/comprobantes/1790351436681-933356790.pdf	4
241	2026-09-25 10:54:04.152153	ENTRADA	01	0000168438	PORTAFOTOCHEKC PARA RRHH Y PAPEL PANTEQUILLA PARA PROYECTOS	84	CONFIRMADO	PEN	1	f002	02	2	2	2	/uploads/comprobantes/1790351644011-61640235.pdf	4
242	2026-09-28 15:03:07.388801	SALIDA	01	0000000044	REQ 44 - RRHH 	484	CONFIRMADO	PEN	1	2026	08	4	3	18	\N	4
243	2026-09-28 15:50:26.582826	SALIDA	13	0000000034	REQ 034 - CONTABILIDAD	568	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
244	2026-10-01 12:06:04.736155	ENTRADA	00	0000001011	RETORNO DE CLUB HOUSE 	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
245	2026-10-01 15:50:38.465284	SALIDA	13	0000000003	REQ 3 ANA MARIA - MOQUEGUA\n	503	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
246	2026-10-02 10:35:22.028214	SALIDA	13	0000000047	REQ 47 - 2026 	484	CONFIRMADO	PEN	1	2026	08	4	3	18	\N	4
247	2026-10-02 16:21:34.470878	SALIDA	13	0000000034	REGULARIZACION REQ 34 - CONTABILIDAD	568	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
248	2026-10-03 12:04:59.127372	SALIDA	13	0000000048	REQ 048 -2026 PROYECTOS	481	CONFIRMADO	PEN	1	2026	08	11	3	143	\N	4
249	2026-10-03 12:10:36.259344	SALIDA	13	0000000049	REQ 49-2026 E IMPLEMENTOS PISCINA(P00603)	481	CONFIRMADO	PEN	1	2026	08	11	5	117	\N	4
250	2026-10-05 09:37:47.408936	SALIDA	01	0000001019		556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
251	2026-10-05 15:32:18.223693	SALIDA	00	0000001021	MOUSE PARA COMERCIAL - CARGO A DIEGO	560	CONFIRMADO	PEN	1	2026	08	12	3	25	\N	4
252	2026-10-06 15:38:54.70275	ENTRADA	01	0000003342		355	CONFIRMADO	PEN	1	E001	02	2	2	2	/uploads/comprobantes/1791319134573-858007237.pdf	4
253	2026-10-06 15:40:31.474444	ENTRADA	01	0000169415		84	CONFIRMADO	PEN	1	F002	02	2	2	2	/uploads/comprobantes/1791319231217-511147658.pdf	4
254	2026-10-06 15:42:30.753569	ENTRADA	01	0000224379		84	CONFIRMADO	PEN	1	F001	02	2	2	2	/uploads/comprobantes/1791319350475-937546690.pdf	4
255	2026-10-06 16:19:35.965124	SALIDA	13	0000000048	REQ 48 - RRHH	484	CONFIRMADO	PEN	1	2026	08	4	3	18	\N	4
256	2026-10-06 16:20:59.530656	SALIDA	13	0000000049	REQ 49 - RRHH	484	CONFIRMADO	PEN	1	2026	08	10	3	18	\N	4
257	2026-10-06 16:48:47.83777	SALIDA	13	0000000043	REQ 43 - PROYECTOS	481	CONFIRMADO	PEN	1	2026	08	11	3	90	\N	4
258	2026-10-07 17:31:29.514212	SALIDA	00	0000001018		511	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
259	2026-10-10 10:48:01.645324	ENTRADA	01	0000000342	SILLA PARA CONTABILIDAD	99	CONFIRMADO	PEN	1	FF01	02	2	2	2	/uploads/comprobantes/1791647281558-977901266.pdf	4
260	2026-10-10 10:57:44.505884	SALIDA	13	0000000033	REQ 33 - SILLA CONTABILIDAD	568	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
261	2026-10-13 10:58:31.552761	SALIDA	00	0000001020	13/10/2026 ENTREGA DE VASOS WHISKEROS 	506	CONFIRMADO	PEN	1	2026	08	3	3	73	\N	4
262	2026-10-13 12:25:28.012391	SALIDA	13			497	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
263	2026-10-15 15:48:13.915468	SALIDA	13	0000000043		481	CONFIRMADO	PEN	1	2026	08	11	3	90	\N	4
264	2026-10-15 16:45:27.187081	ENTRADA	01	0000007457		199	CONFIRMADO	PEN	1	f001	02	12	3	25	/uploads/comprobantes/1792100727111-162494758.pdf	4
265	2026-10-15 17:02:39.525448	SALIDA	13	0000000001		560	CONFIRMADO	PEN	1	2026	08	12	3	25	\N	4
266	2026-10-17 10:10:47.20971	SALIDA	13	0000000042	REQ 42 - RRHH - UTILES PROYECTOS	484	CONFIRMADO	PEN	1	2026	08	11	3	90	\N	4
267	2026-10-17 12:29:21.187403	SALIDA	00	0000001019	17/10/2026 MATAHORMIGAS	556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
268	2026-10-17 12:55:32.298105	SALIDA	00	0000001009		497	CONFIRMADO	PEN	1	2026	08	10	3	7	\N	4
269	2026-10-20 10:36:52.565523	SALIDA	13	0000000002		487	CONFIRMADO	PEN	1	2026	08	8	3	54	\N	4
270	2026-10-23 12:08:14.04034	SALIDA	00	0000001018		511	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
271	2026-10-23 15:42:30.815367	SALIDA	13	0000000038	REQ 038 - OCTUBRE - CONTABILIDAD	568	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
272	2026-10-30 15:08:35.641917	SALIDA	00	0000001019	30/10/2026	556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
273	2026-10-30 15:43:18.587463	SALIDA	13		22/10/2026 	497	CONFIRMADO	PEN	1	2026	08	10	3	7	\N	4
274	2026-10-30 15:46:58.398969	SALIDA	13		29/09/2026	497	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
275	2026-10-30 16:10:47.028064	SALIDA	13	0000000001	27/10/2026 REQ 1 - LEGAL 	573	CONFIRMADO	PEN	1	2026	08	6	3	32	\N	4
276	2026-11-06 15:06:44.876856	SALIDA	00	0000001020		506	CONFIRMADO	PEN	1	2026	08	3	3	73	\N	4
277	2026-11-06 15:18:09.186701	SALIDA	01	0000001020	REGULARIZACIÓN INVENTARIO MERCHA	506	CONFIRMADO	PEN	1	2026	08	3	3	73	\N	4
278	2026-11-07 12:25:28.877682	SALIDA	00	0000001006	7/11/2026	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
279	2026-11-11 12:09:37.926343	ENTRADA	01	0000007479	TINTAS DE MARKETING	199	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
280	2026-11-11 12:25:05.330283	SALIDA	00	0000001021	TINTAS PARA IMPRESORA DE MARKETING	560	CONFIRMADO	PEN	1	2026	08	12	3	83	\N	4
281	2026-11-11 12:45:33.469605	ENTRADA	01	0000007481	ASISTENTE DE GERENCIA	199	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
282	2026-11-11 12:48:44.765208	SALIDA	13	0000000001	REQ 1 - DIEGO - KIT PARA ASISTENTE  DE GERENCIA	560	CONFIRMADO	PEN	1	2026	08	8	3	63	\N	4
283	2026-11-11 16:54:30.614422	ENTRADA	01	0000031762	MAYOLICAS PROYECTOS	548	CONFIRMADO	PEN	1	f027	02	2	2	2	\N	4
284	2026-11-11 17:01:19.417114	ENTRADA	01	0000031761	MAYOLICAS PROYECTOS	548	CONFIRMADO	PEN	1	F027	02	2	2	2	\N	4
285	2026-11-11 17:07:41.092492	ENTRADA	01	0000028874		574	CONFIRMADO	PEN	1	F001	02	2	2	2	\N	4
286	2026-11-12 14:45:59.388669	ENTRADA	00	0000001017	DEVOLUCIÓN MARKETING	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
287	2026-11-12 14:47:32.774974	SALIDA	00	0000001007	ACTIVACIÓN CATÓLICA - CON CARGADOR	507	CONFIRMADO	PEN	1	2026	08	3	3	76	\N	4
288	2026-11-13 13:03:07.693745	ENTRADA	00	0000001017	ENTRADA ALMACEN	535	CONFIRMADO	PEN	1	2026	07	2	2	2	\N	4
289	2026-11-13 13:04:45.373415	SALIDA	00	0000001010	FERIA CONREDE	507	CONFIRMADO	PEN	1	2026	08	3	3	76	\N	4
290	2026-11-18 14:58:16.842525	ENTRADA	01	0000016383	TINTA PARA ATENCIÓN AL CLIENTE	549	CONFIRMADO	PEN	1	F013	02	2	2	2	\N	4
291	2026-11-18 15:03:26.936846	SALIDA	00	0000001021	TINTA PARA ATENCION AL CLIENTE	560	CONFIRMADO	PEN	1	2026	08	6	3	40	\N	4
292	2026-11-20 10:08:00.75521	SALIDA	00	0000001021	1 PACK DE TINTA SE USO PARA LIMPIEZA DE BROTHER Y OTRO PACK PARA LAS TINTAS DE PROYECTOS	560	CONFIRMADO	PEN	1	2026	08	12	3	14	\N	4
293	2026-11-23 09:52:27.660288	SALIDA	13	0000000040	REQ 40- NOVIEMBRE - CONTABILIDAD	568	CONFIRMADO	PEN	1	2026	08	7	3	13	\N	4
294	2026-11-25 15:15:30.186165	SALIDA	13	0000000051	INDUMENTARIA DE GRECIA PARA MARCO Y GUSTAVO	484	CONFIRMADO	PEN	1	2026	08	8	3	51	\N	4
295	2026-11-25 17:30:38.903878	SALIDA	01	0000001006		481	CONFIRMADO	PEN	1	2026	08	11	3	90	\N	4
296	2026-11-26 12:21:40.179641	ENTRADA	01	0000003397		355	CONFIRMADO	PEN	1	E001	02	2	2	2	\N	4
297	2026-11-26 12:24:53.935067	SALIDA	01	0000003397	20/11/2026	556	CONFIRMADO	PEN	1	E001	08	10	3	8	\N	4
298	2026-11-26 18:05:08.250687	SALIDA	00	0000001006	RADIOCOMUNICADORES PARA PROYECTO	481	CONFIRMADO	PEN	1	2026	08	11	5	143	\N	4
299	2026-11-30 15:55:47.528977	SALIDA	00	0000001010	REGULARIZACION EQUIPOS ENTREGADOS A MKT	507	CONFIRMADO	PEN	1	2026	08	3	3	78	\N	4
300	2026-12-01 17:00:22.338732	SALIDA	00	0000001014	1/12/2026 ENTREGA A MKT	483	CONFIRMADO	PEN	1	2026	08	3	3	73	\N	4
301	2026-12-02 15:45:06.607251	SALIDA	13	0000000002	2/12/2026 2 PQT PARA PAOLA	487	CONFIRMADO	PEN	1	2026	08	8	3	7	\N	4
302	2026-12-02 15:58:17.942751	SALIDA	00	0000001014		483	CONFIRMADO	PEN	1	2026	08	3	3	3	\N	4
303	2026-12-02 16:46:51.229075	SALIDA	13		2/12/2026 UTILES DE LIMPIEZA	497	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
304	2026-12-02 16:48:40.063324	SALIDA	13		2/12/2026 UTILES DE LIMPIEZA	497	CONFIRMADO	PEN	1	2026	08	10	3	7	\N	4
305	2026-12-02 16:50:20.411862	SALIDA	00	0000001006	2/12/2026 PAÑOS PARA PROYECTOS	481	CONFIRMADO	PEN	1	2026	08	11	3	86	\N	4
306	2026-12-04 09:25:30.537826	SALIDA	00	0000001015	3/12/2026 SILICONA PARA RRHH	509	CONFIRMADO	PEN	1	2026	08	4	3	18	\N	4
307	2026-12-04 09:26:38.911439	SALIDA	00	0000001019	PAPEL HIGIENICO PARA BAÑOS - PROVISIONAL	556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
308	2026-12-10 15:08:19.782065	SALIDA	00	0000001019	10/12/2026 OFICINAS PDR	556	CONFIRMADO	PEN	1	2026	08	10	3	8	\N	4
\.


--
-- TOC entry 5222 (class 0 OID 17313)
-- Dependencies: 232
-- Data for Name: movimientos_detalle; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.movimientos_detalle (id, cabecera_id, producto_id, cantidad, precio_unitario, porcentaje_descuento, porcentaje_impuesto, costo_unitario, costo_total) FROM stdin;
1	1	1	99	15	0	18	15	1485
2	2	77	22	0	0	18	0	0
3	3	77	12	0	0	18	0	0
4	4	77	2	0	0	18	0	0
5	5	78	2	0	0	18	0	0
6	5	79	3	0	0	18	0	0
7	5	80	31	0	0	18	0	0
8	5	81	5	0	0	18	0	0
9	5	82	4	0	0	18	0	0
10	5	83	7	0	0	18	0	0
11	5	84	1	0	0	18	0	0
12	5	85	8	0	0	18	0	0
13	5	86	1	0	0	18	0	0
14	5	87	2	0	0	18	0	0
15	5	88	3	0	0	18	0	0
16	5	89	2	0	0	18	0	0
17	5	90	24	0	0	18	0	0
18	5	91	2	0	0	18	0	0
19	5	92	1	0	0	18	0	0
20	5	98	2	0	0	18	0	0
21	5	94	4	0	0	18	0	0
22	5	95	3	0	0	18	0	0
23	5	96	13	0	0	18	0	0
24	5	97	9	0	0	18	0	0
25	5	732	4	0	0	18	0	0
26	5	733	2	0	0	18	0	0
27	5	734	7	0	0	18	0	0
28	5	735	10	0	0	18	0	0
29	5	93	2.5	0	0	18	0	0
30	6	93	2.5	0	0	18	0	0
31	6	734	1	0	0	18	0	0
32	6	735	1	0	0	18	0	0
33	6	87	1	0	0	18	0	0
34	6	79	1	0	0	18	0	0
35	6	95	2	0	0	18	0	0
36	6	94	1	0	0	18	0	0
37	7	77	1	0	0	18	0	0
38	8	1	2	0	0	18	0	0
39	8	3	72	0	0	18	0	0
40	8	4	213	0	0	18	0	0
41	8	5	144	0	0	18	0	0
42	8	630	4	0	0	18	0	0
43	8	7	4	0	0	18	0	0
44	8	8	5	0	0	18	0	0
45	8	9	9	0	0	18	0	0
46	8	10	0	0	0	18	0	0
47	8	11	0	0	0	18	0	0
48	8	12	0	0	0	18	0	0
49	8	13	1	0	0	18	0	0
50	8	14	1	0	0	18	0	0
51	8	15	0	0	0	18	0	0
52	8	16	1	0	0	18	0	0
53	8	17	1	0	0	18	0	0
54	8	18	1	0	0	18	0	0
55	8	19	1	0	0	18	0	0
56	8	20	85	0	0	18	0	0
57	8	21	21	0	0	18	0	0
58	8	22	15	0	0	18	0	0
59	8	23	25	0	0	18	0	0
60	8	24	10	0	0	18	0	0
61	8	25	24	0	0	18	0	0
62	8	26	17	0	0	18	0	0
63	8	27	16	0	0	18	0	0
64	8	28	7	0	0	18	0	0
65	8	29	2	0	0	18	0	0
66	8	30	14	0	0	18	0	0
67	8	31	10	0	0	18	0	0
68	9	32	12	0	0	18	0	0
69	9	33	11	0	0	18	0	0
70	9	34	11	0	0	18	0	0
71	9	35	2	0	0	18	0	0
72	9	38	5	0	0	18	0	0
73	9	39	14	0	0	18	0	0
74	9	40	3	0	0	18	0	0
75	9	41	2	0	0	18	0	0
76	9	42	50	0	0	18	0	0
77	9	43	16	0	0	18	0	0
78	9	44	10	0	0	18	0	0
79	9	45	29	0	0	18	0	0
80	9	46	7	0	0	18	0	0
81	9	48	7	0	0	18	0	0
82	9	49	6	0	0	18	0	0
83	9	50	103	0	0	18	0	0
84	9	51	109	0	0	18	0	0
85	9	52	2	0	0	18	0	0
86	9	53	1	0	0	18	0	0
87	9	54	1	0	0	18	0	0
88	9	55	2	0	0	18	0	0
89	9	56	10	0	0	18	0	0
90	9	57	1	0	0	18	0	0
91	9	58	3	0	0	18	0	0
92	9	59	3	0	0	18	0	0
93	9	60	7	0	0	18	0	0
94	9	61	283	0	0	18	0	0
95	10	62	8	0	0	18	0	0
96	10	63	3	0	0	18	0	0
97	10	64	1	0	0	18	0	0
98	10	65	3	0	0	18	0	0
99	10	690	74	0	0	18	0	0
100	10	691	60	0	0	18	0	0
101	10	692	60	0	0	18	0	0
102	10	693	5	0	0	18	0	0
103	10	694	6	0	0	18	0	0
104	10	695	3	0	0	18	0	0
105	10	696	1	0	0	18	0	0
106	10	697	2	0	0	18	0	0
107	10	698	1	0	0	18	0	0
108	10	699	3	0	0	18	0	0
109	10	700	2	0	0	18	0	0
110	10	701	8	0	0	18	0	0
111	10	702	18	0	0	18	0	0
112	10	703	1	0	0	18	0	0
113	10	6	4	0	0	18	0	0
114	10	706	3	0	0	18	0	0
115	10	707	3	0	0	18	0	0
116	10	708	1	0	0	18	0	0
117	11	42	1	0	0	18	0	0
120	13	103	60	0	0	18	0	0
121	13	104	70	0	0	18	0	0
122	13	107	1	0	0	18	0	0
123	13	108	1	0	0	18	0	0
124	13	109	1	0	0	18	0	0
125	13	110	3	0	0	18	0	0
126	13	111	5	0	0	18	0	0
127	13	112	1	0	0	18	0	0
128	13	113	1	0	0	18	0	0
129	13	115	1	0	0	18	0	0
130	13	116	1	0	0	18	0	0
131	13	117	1	0	0	18	0	0
132	13	118	3	0	0	18	0	0
133	13	119	2	0	0	18	0	0
134	13	120	1	0	0	18	0	0
135	13	121	6	0	0	18	0	0
136	13	755	2	0	0	18	0	0
137	13	757	1	0	0	18	0	0
138	13	758	1	0	0	18	0	0
139	13	759	1	0	0	18	0	0
200	14	849	1	0	0	18	0	0
201	14	850	1	0	0	18	0	0
202	14	851	1	0	0	18	0	0
203	14	852	1	0	0	18	0	0
204	14	853	1	0	0	18	0	0
205	14	854	1	0	0	18	0	0
206	14	855	1	0	0	18	0	0
207	14	856	1	0	0	18	0	0
208	14	857	6	0	0	18	0	0
209	14	858	1	0	0	18	0	0
210	14	859	1	0	0	18	0	0
211	14	860	1	0	0	18	0	0
212	14	861	1	0	0	18	0	0
213	14	862	1	0	0	18	0	0
214	14	863	4	0	0	18	0	0
215	14	864	4	0	0	18	0	0
216	14	865	1	0	0	18	0	0
217	14	866	1	0	0	18	0	0
218	14	867	1	0	0	18	0	0
219	14	868	4	0	0	18	0	0
220	14	869	2	0	0	18	0	0
221	14	870	1	0	0	18	0	0
222	14	871	1	0	0	18	0	0
223	14	872	1	0	0	18	0	0
224	14	873	1	0	0	18	0	0
225	14	874	1	0	0	18	0	0
226	14	875	1	0	0	18	0	0
227	14	876	1	0	0	18	0	0
228	14	877	1	0	0	18	0	0
229	14	879	1	0	0	18	0	0
230	15	855	1	0	0	18	0	0
231	16	42	1	0	0	18	0	0
232	17	90	2	0	0	18	0	0
233	18	42	2	0	0	18	0	0
234	19	3	6	0	0	18	0	0
235	19	77	5	0	0	18	0	0
236	19	64	1	0	0	18	0	0
237	19	697	1	0	0	18	0	0
238	20	735	4	0	0	18	0	0
239	21	77	1	0	0	18	0	0
240	22	703	1	0	0	18	0	0
241	22	3	1	0	0	18	0	0
242	23	104	1	0	0	18	0	0
243	24	104	1	0	0	18	0	0
244	25	880	1	0	0	18	0	0
245	26	880	1	0	0	18	0	0
246	27	90	1	0	0	18	0	0
247	28	849	1	0	0	18	0	0
248	28	852	1	0	0	18	0	0
249	28	859	1	0	0	18	0	0
250	28	871	1	0	0	18	0	0
251	28	875	1	0	0	18	0	0
252	28	877	1	0	0	18	0	0
253	28	870	1	0	0	18	0	0
254	29	77	3	0	0	18	0	0
255	30	85	2	0	0	18	0	0
256	30	88	1	0	0	18	0	0
257	31	90	1	0	0	18	0	0
258	32	90	4	0	0	18	0	0
259	33	1	1	0	0	18	0	0
260	34	61	10	0	0	18	0	0
261	35	900	20	2.2881	0	18	2.2881	45.762
262	35	87	8	14.2373	0	18	14.2373	113.8984
263	35	901	4	11.3305	0	18	11.3305	45.322
264	35	85	6	7.2034	0	18	7.2034	43.2204
265	35	735	20	3.2203	0	18	3.2203	64.406
266	36	84	2	21.1864	0	18	21.1864	42.3728
267	36	907	3	5.5085	0	18	5.5085	16.5255
268	36	902	6	2.5424	0	18	2.5424	15.2544
269	36	86	24	1.024	0	18	1.024	24.576
270	36	903	6	15.2542	0	18	15.2542	91.5252
271	36	915	15	3.6723	0	18	3.6723	55.0845
272	36	904	3	25.4237	0	18	25.4237	76.2711
273	36	940	6	15.2542	0	18	15.2542	91.5252
274	36	78	2	11.0169	0	18	11.0169	22.0338
275	36	905	8	15.2542	0	18	15.2542	122.0336
276	36	906	3	6.3559	0	18	6.3559	19.0677
277	37	940	1	15.2542	0	18	15.2542	15.2542
278	37	86	6	0.983	0	18	0.983	5.898
279	38	940	1	15.2542	0	18	15.2542	15.2542
280	38	904	1	25.4237	0	18	25.4237	25.4237
281	39	23	1	0	0	18	0	0
282	40	46	1	0	0	18	0	0
283	40	699	1	0	0	18	0	0
284	40	698	1	0	0	18	0	0
285	41	941	1	0	0	18	0	0
286	41	942	1	0	0	18	0	0
287	41	943	1	0	0	18	0	0
288	41	944	1	0	0	18	0	0
289	41	945	1	0	0	18	0	0
290	41	946	1	0	0	18	0	0
291	41	947	3	0	0	18	0	0
292	41	948	1	0	0	18	0	0
293	41	949	1	0	0	18	0	0
294	41	950	1	0	0	18	0	0
295	41	951	1	0	0	18	0	0
296	41	952	1	0	0	18	0	0
297	41	953	1	0	0	18	0	0
298	41	954	2	0	0	18	0	0
299	41	955	1	0	0	18	0	0
300	41	956	1	0	0	18	0	0
301	41	957	1	0	0	18	0	0
302	41	958	1	0	0	18	0	0
303	41	959	1	0	0	18	0	0
304	41	960	1	0	0	18	0	0
305	41	961	1	0	0	18	0	0
306	41	962	1	0	0	18	0	0
307	41	963	1	0	0	18	0	0
308	41	964	1	0	0	18	0	0
309	41	965	1	0	0	18	0	0
310	42	967	2	0	0	18	0	0
311	42	968	1	0	0	18	0	0
312	42	969	1	0	0	18	0	0
313	42	970	1	0	0	18	0	0
314	42	971	1	0	0	18	0	0
315	42	972	1	0	0	18	0	0
316	42	973	4	0	0	18	0	0
317	42	974	1	0	0	18	0	0
318	42	975	1	0	0	18	0	0
319	42	976	1	0	0	18	0	0
320	42	977	1	0	0	18	0	0
321	42	978	1	0	0	18	0	0
322	42	979	1	0	0	18	0	0
323	42	980	1	0	0	18	0	0
324	42	981	1	0	0	18	0	0
325	42	982	1	0	0	18	0	0
326	42	983	1	0	0	18	0	0
327	42	984	2	0	0	18	0	0
328	42	985	2	0	0	18	0	0
329	42	986	2	0	0	18	0	0
330	42	987	1	0	0	18	0	0
331	42	988	5	0	0	18	0	0
332	42	989	4	0	0	18	0	0
333	42	990	3	0	0	18	0	0
334	42	991	1	0	0	18	0	0
335	42	992	1	0	0	18	0	0
336	43	77	1	0	0	18	0	0
337	44	3	1	0	0	18	0	0
338	45	95	1	0	0	18	0	0
339	46	987	1	0	0	18	0	0
340	46	986	1	0	0	18	0	0
341	46	985	1	0	0	18	0	0
342	46	984	1	0	0	18	0	0
343	47	880	1	200	0	0	200	200
344	48	880	1	200	0	0	200	200
345	49	10	6	0.9746	0	18	0.9746	5.8476
346	49	11	6	1.6949	0	18	1.6949	10.1694
347	49	13	6	1.6949	0	18	1.6949	10.1694
348	49	15	6	1.6949	0	18	1.6949	10.1694
349	49	16	4	2.5424	0	18	2.5424	10.1696
350	49	17	4	2.5424	0	18	2.5424	10.1696
351	49	18	4	2.5424	0	18	2.5424	10.1696
352	49	19	4	2.5424	0	18	2.5424	10.1696
353	49	59	3	6.6102	0	18	6.6102	19.8306
354	49	700	8	4.1102	0	18	4.1102	32.8816
355	49	703	8	3.3051	0	18	3.3051	26.4408
356	49	705	8	3.3051	0	18	3.3051	26.4408
357	49	709	12	0.8475	0	18	0.8475	10.17
358	49	994	3	7.9661	0	18	7.9661	23.8983
359	50	995	6	3.5169	0	18	3.5169	21.1014
360	51	77	1	0	0	18	0	0
361	51	994	1	7.9661	0	18	7.9661	7.9661
362	51	43	1	0	0	18	0	0
363	51	995	1	3.5169	0	18	3.5169	3.5169
364	51	709	1	0.8475	0	18	0.8475	0.8475
365	52	1000	100	8.6864	0	18	8.6864	868.64
366	53	996	60	2.7034	0	18	2.7034	162.204
367	53	997	3	2.2203	0	18	2.2203	6.6609
368	53	998	2	7.0593	0	18	7.0593	14.1186
369	53	53	2	1.3983	0	18	1.3983	2.7966
370	53	54	2	1.3983	0	18	1.3983	2.7966
371	53	1003	72	3.6931	0	18	3.6931	265.9032
372	53	690	1	2.7627	0	18	2.7627	2.7627
373	53	999	10	0.9161	0	18	0.9161	9.161
374	53	1001	24	0.8651	0	18	0.8651	20.7624
375	53	1002	50	0.3027	0	18	0.3027	15.135
376	54	1000	4	8.6864	0	18	8.6864	34.7456
377	54	694	3	0	0	18	0	0
378	54	709	1	0.8475	0	18	0.8475	0.8475
379	54	999	1	0.9161	0	18	0.9161	0.9161
380	54	49	1	0	0	18	0	0
381	55	1004	1	22.0339	0	18	22.0339	22.0339
382	56	991	1	0	0	18	0	0
383	56	990	3	0	0	18	0	0
384	56	989	3	0	0	18	0	0
385	56	988	3	0	0	18	0	0
386	56	1004	1	22.0339	0	18	22.0339	22.0339
387	56	1000	4	8.6864	0	18	8.6864	34.7456
388	56	1002	7	0.3027	0	18	0.3027	2.1189
389	56	61	50	0	0	18	0	0
390	56	700	2	3.2882	0	18	3.2882	6.5764
391	56	3	12	0	0	18	0	0
392	57	862	1	0	0	18	0	0
393	57	861	1	0	0	18	0	0
394	58	80	2	0	0	18	0	0
395	59	3	4	0	0	18	0	0
396	59	62	4	0	0	18	0	0
397	60	1005	100	18.7288	0	18	18.7288	1872.88
398	60	1006	200	9.3644	0	18	9.3644	1872.88
399	61	1006	4	9.3644	0	18	9.3644	37.4576
400	61	1005	1	18.7288	0	18	18.7288	18.7288
401	62	59	1	3.3051	0	18	3.3051	3.3051
402	63	915	1	3.6723	0	18	3.6723	3.6723
403	63	904	1	25.4237	0	18	25.4237	25.4237
404	64	1000	5	8.6864	0	18	8.6864	43.432
405	65	7	1	0	0	18	0	0
406	65	49	1	0	0	18	0	0
407	65	20	1	0	0	18	0	0
408	65	1000	5	8.6864	0	18	8.6864	43.432
409	65	1001	2	0.8651	0	18	0.8651	1.7302
410	65	3	2	0	0	18	0	0
411	65	8	1	0	0	18	0	0
412	65	709	1	0.8475	0	18	0.8475	0.8475
413	65	41	1	0	0	18	0	0
414	65	46	2	0	0	18	0	0
415	65	38	1	0	0	18	0	0
416	66	8	1	0	0	18	0	0
417	66	33	1	0	0	18	0	0
418	66	1000	1	8.6864	0	18	8.6864	8.6864
419	66	1002	1	0.3027	0	18	0.3027	0.3027
420	67	1000	2	8.6864	0	18	8.6864	17.3728
421	67	3	2	0	0	18	0	0
422	67	61	10	0	0	18	0	0
423	68	105	1	0	0	18	0	0
424	69	105	1	0	0	18	0	0
425	70	105	1	0	0	18	0	0
426	71	60	1	0	0	18	0	0
427	72	90	4	0	0	18	0	0
428	73	1045	8	0	0	18	0	0
429	73	114	1	0	0	18	0	0
430	73	203	1	0	0	18	0	0
431	73	204	1	0	0	18	0	0
432	73	206	1	0	0	18	0	0
433	73	205	16	0	0	18	0	0
434	73	1043	10	0	0	18	0	0
435	73	1044	4	0	0	18	0	0
436	73	122	8	0	0	18	0	0
437	73	123	4	0	0	18	0	0
438	73	124	4	0	0	18	0	0
439	73	125	2	0	0	18	0	0
440	73	126	4	0	0	18	0	0
441	73	127	1	0	0	18	0	0
442	73	128	2	0	0	18	0	0
443	73	129	1	0	0	18	0	0
444	73	130	3	0	0	18	0	0
445	73	131	4	0	0	18	0	0
446	73	132	3	0	0	18	0	0
447	73	133	6	0	0	18	0	0
448	73	1035	1	0	0	18	0	0
449	73	1036	3	0	0	18	0	0
450	73	1037	1	0	0	18	0	0
451	73	1038	1	0	0	18	0	0
452	73	207	2	0	0	18	0	0
453	73	208	2	0	0	18	0	0
454	73	209	5	0	0	18	0	0
455	73	848	2	0	0	18	0	0
456	73	1011	1	0	0	18	0	0
457	73	1012	1	0	0	18	0	0
458	73	1013	1	0	0	18	0	0
459	73	1014	1	0	0	18	0	0
460	73	1015	3	0	0	18	0	0
461	73	1016	6	0	0	18	0	0
462	73	1017	4	0	0	18	0	0
463	73	1018	2	0	0	18	0	0
464	73	1019	1	0	0	18	0	0
465	73	1020	1	0	0	18	0	0
466	73	1021	1	0	0	18	0	0
467	73	1022	1	0	0	18	0	0
468	74	91	1	0	0	18	0	0
469	74	733	1	0	0	18	0	0
470	74	80	2	0	0	18	0	0
471	74	905	1	15.2542	0	18	15.2542	15.2542
472	74	96	1	0	0	18	0	0
473	74	83	1	0	0	18	0	0
474	74	903	1	15.2542	0	18	15.2542	15.2542
475	74	940	1	15.2542	0	18	15.2542	15.2542
476	74	84	1	14.1243	0	18	14.1243	14.1243
477	74	1045	1	0	0	18	0	0
478	74	97	2	0	0	18	0	0
479	75	58	1	0	0	18	0	0
480	75	10	1	0.9746	0	18	0.9746	0.9746
481	76	16	1	2.0339	0	18	2.0339	2.0339
482	77	1046	1	3.3898	0	18	3.3898	3.3898
483	78	1047	1	18.6441	0	18	18.6441	18.6441
484	79	1048	1	12.7119	0	18	12.7119	12.7119
485	79	1049	1	1.2712	0	18	1.2712	1.2712
486	80	1051	1	23.7288	0	18	23.7288	23.7288
487	80	1052	2	7.2034	0	18	7.2034	14.4068
488	80	1049	1	1.2712	0	18	1.2712	1.2712
489	80	1053	2	1.6949	0	18	1.6949	3.3898
490	80	1050	1	4.2373	0	18	4.2373	4.2373
491	81	1054	1	15.2542	0	18	15.2542	15.2542
492	82	1055	1	7.6271	0	18	7.6271	7.6271
493	82	1057	1	16.5254	0	18	16.5254	16.5254
494	82	1056	1	14.4068	0	18	14.4068	14.4068
495	82	1058	1	5.0847	0	18	5.0847	5.0847
496	82	1059	1	2.1186	0	18	2.1186	2.1186
497	82	1060	1	5.0847	0	18	5.0847	5.0847
498	83	1061	1	63.5593	0	18	63.5593	63.5593
499	83	1062	1	16.9492	0	18	16.9492	16.9492
500	84	1064	1	10.1695	0	18	10.1695	10.1695
501	84	1063	1	2.3729	0	18	2.3729	2.3729
502	85	1065	1	127.1186	0	18	127.1186	127.1186
503	86	1067	1	15.2542	0	18	15.2542	15.2542
504	86	1068	1	1.6949	0	18	1.6949	1.6949
505	87	1066	1	1.6949	0	18	1.6949	1.6949
506	88	1070	1	18.6441	0	18	18.6441	18.6441
507	88	1069	1	5.9322	0	18	5.9322	5.9322
508	89	1077	1	18.6441	0	18	18.6441	18.6441
509	90	1079	1	19.0678	0	18	19.0678	19.0678
510	90	1078	3	8.4746	0	18	8.4746	25.4238
511	90	1080	1	11.0169	0	18	11.0169	11.0169
512	90	1081	1	74.5763	0	18	74.5763	74.5763
513	90	1082	1	63.5593	0	18	63.5593	63.5593
514	90	1083	5	14.4068	0	18	14.4068	72.034
515	90	1084	12	1.6949	0	18	1.6949	20.3388
516	90	1085	2	12.7119	0	18	12.7119	25.4238
517	90	1086	1	8.4746	0	18	8.4746	8.4746
518	90	1079	1	19.0678	0	18	19.0678	19.0678
519	90	1088	2	12.7119	0	18	12.7119	25.4238
520	90	1087	2	12.7119	0	18	12.7119	25.4238
521	91	1100	29	0	0	18	0	0
522	91	1101	23	0	0	18	0	0
523	91	1102	4	0	0	18	0	0
524	91	1103	7	0	0	18	0	0
525	91	1104	15	0	0	18	0	0
526	91	1105	18	0	0	18	0	0
527	91	1106	17	0	0	18	0	0
528	91	1107	41	0	0	18	0	0
529	91	1108	1	0	0	18	0	0
530	91	1109	4	0	0	18	0	0
531	91	1110	12	0	0	18	0	0
532	91	1111	18	0	0	18	0	0
533	91	1112	2	0	0	18	0	0
534	91	1113	11	0	0	18	0	0
535	91	1114	8	0	0	18	0	0
536	91	1115	25	0	0	18	0	0
537	91	1116	12	0	0	18	0	0
538	91	1117	21	0	0	18	0	0
539	91	1118	4	0	0	18	0	0
540	91	1119	8	0	0	18	0	0
541	91	1120	23	0	0	18	0	0
542	91	1121	1	0	0	18	0	0
543	91	1122	2	0	0	18	0	0
544	91	1123	14	0	0	18	0	0
545	91	1124	1	0	0	18	0	0
546	91	1125	2	0	0	18	0	0
547	91	1126	2	0	0	18	0	0
548	91	1127	11	0	0	18	0	0
549	91	1128	1	0	0	18	0	0
550	91	1129	1	0	0	18	0	0
551	92	1130	1	0	0	18	0	0
552	92	1131	1	0	0	18	0	0
553	92	1132	1	0	0	18	0	0
554	92	1133	1	0	0	18	0	0
555	92	1134	1	0	0	18	0	0
556	92	1135	1	0	0	18	0	0
557	92	1136	1	0	0	18	0	0
558	92	1137	1	0	0	18	0	0
559	92	1138	1	0	0	18	0	0
560	92	1139	1	0	0	18	0	0
561	92	1140	1	0	0	18	0	0
562	92	1141	1	0	0	18	0	0
563	92	1142	1	0	0	18	0	0
564	92	1143	1	0	0	18	0	0
565	92	1144	1	0	0	18	0	0
566	92	1145	1	0	0	18	0	0
567	92	1146	1	0	0	18	0	0
568	92	1147	1	0	0	18	0	0
569	92	1148	1	0	0	18	0	0
570	92	1149	1	0	0	18	0	0
571	92	1150	1	0	0	18	0	0
572	92	1151	1	0	0	18	0	0
573	92	1152	1	0	0	18	0	0
574	92	1153	1	0	0	18	0	0
575	92	1154	1	0	0	18	0	0
576	92	1155	1	0	0	18	0	0
577	92	1156	1	0	0	18	0	0
578	92	1157	1	0	0	18	0	0
579	92	1158	1	0	0	18	0	0
580	92	1159	1	0	0	18	0	0
581	93	1160	1	0	0	18	0	0
582	93	1161	1	0	0	18	0	0
583	93	1162	1	0	0	18	0	0
584	93	1163	1	0	0	18	0	0
585	93	1164	1	0	0	18	0	0
586	93	1165	1	0	0	18	0	0
587	93	1166	1	0	0	18	0	0
588	93	1167	1	0	0	18	0	0
589	93	1168	1	0	0	18	0	0
590	93	1169	1	0	0	18	0	0
591	93	1170	1	0	0	18	0	0
592	93	1171	1	0	0	18	0	0
593	93	1172	1	0	0	18	0	0
594	93	1173	7	0	0	18	0	0
595	93	1174	2	0	0	18	0	0
596	93	1175	1	0	0	18	0	0
597	93	1176	177	0	0	18	0	0
598	93	1177	1	0	0	18	0	0
599	93	1178	1	0	0	18	0	0
600	93	1179	1	0	0	18	0	0
601	93	1180	1	0	0	18	0	0
602	93	1181	1	0	0	18	0	0
603	93	1182	1	0	0	18	0	0
604	93	1183	1	0	0	18	0	0
605	93	1184	1	0	0	18	0	0
606	93	1185	1	0	0	18	0	0
607	93	1281	2	0	0	18	0	0
608	93	1187	1	0	0	18	0	0
609	93	1188	1	0	0	18	0	0
610	93	1189	1	0	0	18	0	0
611	94	1190	1	0	0	18	0	0
612	94	1191	1	0	0	18	0	0
613	94	1192	1	0	0	18	0	0
614	94	1194	1	0	0	18	0	0
615	94	1195	1	0	0	18	0	0
616	94	1196	1	0	0	18	0	0
617	94	1197	1	0	0	18	0	0
618	94	1199	1	0	0	18	0	0
619	94	1200	1	0	0	18	0	0
620	94	1201	1	0	0	18	0	0
621	94	1202	1	0	0	18	0	0
622	94	1203	1	0	0	18	0	0
623	94	1204	2	0	0	18	0	0
624	94	1205	1	0	0	18	0	0
625	94	1206	1	0	0	18	0	0
626	94	1207	1	0	0	18	0	0
627	94	1208	1	0	0	18	0	0
628	94	1209	1	0	0	18	0	0
629	94	1210	1	0	0	18	0	0
630	94	1211	1	0	0	18	0	0
631	94	1212	2	0	0	18	0	0
632	94	1213	2	0	0	18	0	0
633	94	1214	1	0	0	18	0	0
634	94	1215	1	0	0	18	0	0
635	94	1216	1	0	0	18	0	0
636	94	1217	1	0	0	18	0	0
637	94	1218	1	0	0	18	0	0
638	94	1219	1	0	0	18	0	0
639	94	1220	1	0	0	18	0	0
640	94	1221	1	0	0	18	0	0
641	95	1222	1	0	0	18	0	0
642	95	1223	1	0	0	18	0	0
643	95	1224	1	0	0	18	0	0
644	95	1225	1	0	0	18	0	0
645	95	1226	1	0	0	18	0	0
646	95	1227	1	0	0	18	0	0
647	95	1228	1	0	0	18	0	0
648	95	1229	1	0	0	18	0	0
649	95	1230	1	0	0	18	0	0
650	95	1231	1	0	0	18	0	0
651	95	1232	1	0	0	18	0	0
652	95	1233	1	0	0	18	0	0
653	95	1234	1	0	0	18	0	0
654	95	1235	1	0	0	18	0	0
655	95	1236	1	0	0	18	0	0
656	95	1237	1	0	0	18	0	0
657	95	1238	1	0	0	18	0	0
658	95	1239	1	0	0	18	0	0
659	95	1240	1	0	0	18	0	0
660	95	1241	1	0	0	18	0	0
661	95	1242	1	0	0	18	0	0
662	95	1243	1	0	0	18	0	0
663	95	1244	1	0	0	18	0	0
664	95	1245	1	0	0	18	0	0
665	95	1246	1	0	0	18	0	0
666	95	1247	1	0	0	18	0	0
667	95	1248	1	0	0	18	0	0
668	95	1249	1	0	0	18	0	0
669	95	1251	1	0	0	18	0	0
670	95	1252	1	0	0	18	0	0
671	96	1253	1	0	0	18	0	0
672	96	1254	1	0	0	18	0	0
673	96	1255	1	0	0	18	0	0
674	96	1256	1	0	0	18	0	0
675	96	1257	1	0	0	18	0	0
676	96	1258	1	0	0	18	0	0
677	96	1259	1	0	0	18	0	0
678	96	1260	1	0	0	18	0	0
679	96	1261	1	0	0	18	0	0
680	96	1262	1	0	0	18	0	0
681	96	1263	1	0	0	18	0	0
682	96	1264	1	0	0	18	0	0
683	96	1265	1	0	0	18	0	0
684	96	1266	1	0	0	18	0	0
685	96	1267	1	0	0	18	0	0
686	96	1268	1	0	0	18	0	0
687	96	1269	1	0	0	18	0	0
688	96	1270	1	0	0	18	0	0
689	96	1271	1	0	0	18	0	0
690	96	1272	1	0	0	18	0	0
691	96	1273	1	0	0	18	0	0
692	96	1274	1	0	0	18	0	0
693	96	1275	1	0	0	18	0	0
694	96	1276	1	0	0	18	0	0
695	96	1277	1	0	0	18	0	0
696	96	1278	1	0	0	18	0	0
697	96	1279	1	0	0	18	0	0
698	96	1280	1	0	0	18	0	0
699	96	1282	22	0	0	18	0	0
700	97	1283	1	0	0	18	0	0
701	97	1284	3	0	0	18	0	0
702	97	1285	2	0	0	18	0	0
703	97	1286	1	0	0	18	0	0
704	97	1287	1	0	0	18	0	0
705	97	1288	1	0	0	18	0	0
706	97	1289	2	0	0	18	0	0
707	97	1290	1	0	0	18	0	0
708	97	1291	2	0	0	18	0	0
709	97	1292	1	0	0	18	0	0
710	97	1293	4	0	0	18	0	0
711	97	1294	4	0	0	18	0	0
712	97	1295	1	0	0	18	0	0
713	97	1296	1	0	0	18	0	0
714	97	1297	1	0	0	18	0	0
715	97	1298	1	0	0	18	0	0
716	97	1299	3	0	0	18	0	0
717	97	1300	1	0	0	18	0	0
718	97	1301	2	0	0	18	0	0
719	97	1302	1	0	0	18	0	0
720	97	1303	1	0	0	18	0	0
721	97	1304	40	0	0	18	0	0
722	97	1305	1	0	0	18	0	0
723	97	1306	1	0	0	18	0	0
724	97	1307	2	0	0	18	0	0
725	97	1308	1	0	0	18	0	0
726	97	1309	2	0	0	18	0	0
727	97	1310	3	0	0	18	0	0
728	97	1311	6	0	0	18	0	0
729	97	1312	1	0	0	18	0	0
730	97	1313	2	0	0	18	0	0
731	97	1314	7	0	0	18	0	0
732	97	1315	90	0	0	18	0	0
733	98	1316	1	0	0	18	0	0
734	98	1319	1	0	0	18	0	0
735	98	1320	1	0	0	18	0	0
736	98	1321	1	0	0	18	0	0
737	98	1322	1	0	0	18	0	0
738	98	1323	1	0	0	18	0	0
739	98	1324	1	0	0	18	0	0
740	98	1325	1	0	0	18	0	0
741	98	1326	1	0	0	18	0	0
742	98	1327	1	0	0	18	0	0
743	98	1328	1	0	0	18	0	0
744	98	1329	1	0	0	18	0	0
745	98	1330	1	0	0	18	0	0
746	98	1331	1	0	0	18	0	0
747	98	1332	1	0	0	18	0	0
748	98	1333	1	0	0	18	0	0
749	98	1334	1	0	0	18	0	0
750	98	1335	1	0	0	18	0	0
751	98	1336	1	0	0	18	0	0
752	98	1337	1	0	0	18	0	0
753	98	1338	1	0	0	18	0	0
754	98	1339	1	0	0	18	0	0
755	98	1340	1	0	0	18	0	0
756	98	1341	1	0	0	18	0	0
757	98	1342	1	0	0	18	0	0
758	98	1317	1	0	0	18	0	0
759	98	1318	1	0	0	18	0	0
760	99	1343	1	0	0	18	0	0
761	99	1344	1	0	0	18	0	0
762	99	1345	1	0	0	18	0	0
763	99	1346	1	0	0	18	0	0
764	99	1347	1	0	0	18	0	0
765	99	1348	1	0	0	18	0	0
766	99	1349	1	0	0	18	0	0
767	99	1350	1	0	0	18	0	0
768	99	1351	14	0	0	18	0	0
769	99	1352	4	0	0	18	0	0
770	99	1353	1	0	0	18	0	0
771	99	1354	1	0	0	18	0	0
772	99	1355	1	0	0	18	0	0
773	99	1356	0.5	0	0	18	0	0
774	99	1357	2	0	0	18	0	0
775	99	1358	12	0	0	18	0	0
776	99	1359	50	0	0	18	0	0
777	100	1389	3	295.7627	0	18	295.7627	887.2881
778	100	1390	3	59.1949	0	18	59.1949	177.5847
779	100	1391	3	253.8347	0	18	253.8347	761.5041
780	100	1392	115	74.1525	0	18	74.1525	8527.537
781	100	1393	8.58	141.5297	0	18	141.5297	1214.3248
782	100	1394	1	8.3898	0	18	8.3898	8.3898
783	100	1395	3	338.9025	0	18	338.9025	1016.7075
784	100	1396	18	109.322	0	18	109.322	1967.796
785	100	1397	7	8.378	0	18	8.378	58.646
786	100	1398	3	185.5932	0	18	185.5932	556.7796
787	101	1399	24	135.6017	0	18	135.6017	3254.441
788	102	1400	12	40.1695	0	18	40.1695	482.034
789	102	1401	6	9.1102	0	18	9.1102	54.6612
790	102	1402	1	16.0169	0	18	16.0169	16.0169
791	102	1403	4	376.2712	0	18	376.2712	1505.0848
792	102	1404	3	37.2034	0	18	37.2034	111.6102
793	102	1405	2	77.9661	0	18	77.9661	155.9322
794	102	1406	10	2.1186	0	18	2.1186	21.186
795	102	1407	3	16.0169	0	18	16.0169	48.0507
796	102	1408	2	31.3559	0	18	31.3559	62.7118
797	102	1409	2	4.1525	0	18	4.1525	8.305
798	103	1046	1	3.3898	0	18	3.3898	3.3898
799	104	1047	1	18.6441	0	18	18.6441	18.6441
800	105	1061	1	63.5593	0	18	63.5593	63.5593
801	105	1054	1	15.2542	0	18	15.2542	15.2542
802	105	1062	1	16.9492	0	18	16.9492	16.9492
803	106	1067	1	15.2542	0	18	15.2542	15.2542
804	106	1068	1	1.6949	0	18	1.6949	1.6949
805	106	1066	1	1.6949	0	18	1.6949	1.6949
806	107	1065	1	127.1186	0	18	127.1186	127.1186
807	108	1048	1	12.7119	0	18	12.7119	12.7119
808	108	1049	2	1.2712	0	18	1.2712	2.5424
809	108	1055	1	7.6271	0	18	7.6271	7.6271
810	108	1057	1	16.5254	0	18	16.5254	16.5254
811	108	1056	1	14.4068	0	18	14.4068	14.4068
812	108	1058	1	5.0847	0	18	5.0847	5.0847
813	108	1059	1	2.1186	0	18	2.1186	2.1186
814	108	1060	1	5.0847	0	18	5.0847	5.0847
815	109	1064	1	10.1695	0	18	10.1695	10.1695
816	109	1063	1	2.3729	0	18	2.3729	2.3729
817	109	1070	1	18.6441	0	18	18.6441	18.6441
818	109	1069	1	5.9322	0	18	5.9322	5.9322
819	110	1051	1	23.7288	0	18	23.7288	23.7288
820	110	1052	2	7.2034	0	18	7.2034	14.4068
821	110	1053	2	1.6949	0	18	1.6949	3.3898
822	110	1050	1	4.2373	0	18	4.2373	4.2373
823	111	1077	1	18.6441	0	18	18.6441	18.6441
824	111	1287	1	0	0	18	0	0
825	111	1079	2	19.0678	0	18	19.0678	38.1356
826	111	1078	3	8.4746	0	18	8.4746	25.4238
827	111	1080	1	11.0169	0	18	11.0169	11.0169
828	111	1081	1	74.5763	0	18	74.5763	74.5763
829	111	1082	1	63.5593	0	18	63.5593	63.5593
830	111	1083	5	14.4068	0	18	14.4068	72.034
831	111	1084	12	1.6949	0	18	1.6949	20.3388
832	111	1085	2	12.7119	0	18	12.7119	25.4238
833	111	1086	1	8.4746	0	18	8.4746	8.4746
834	111	1088	2	12.7119	0	18	12.7119	25.4238
835	111	1087	2	12.7119	0	18	12.7119	25.4238
836	111	1389	3	295.7627	0	18	295.7627	887.2881
837	111	1390	3	59.1949	0	18	59.1949	177.5847
838	111	1391	3	253.8347	0	18	253.8347	761.5041
839	111	1392	115	74.1525	0	18	74.1525	8527.537
840	111	1393	8.58	141.5297	0	18	141.5297	1214.3248
841	111	1394	1	8.3898	0	18	8.3898	8.3898
842	111	1395	3	338.9025	0	18	338.9025	1016.7075
843	111	1396	18	109.322	0	18	109.322	1967.796
844	111	1397	7	8.378	0	18	8.378	58.646
845	111	1398	3	185.5932	0	18	185.5932	556.7796
846	111	1399	24	135.6017	0	18	135.6017	3254.441
847	111	1400	12	40.1695	0	18	40.1695	482.034
848	111	1401	6	9.1102	0	18	9.1102	54.6612
849	111	1402	1	16.0169	0	18	16.0169	16.0169
850	111	1403	4	376.2712	0	18	376.2712	1505.0848
851	111	1404	3	37.2034	0	18	37.2034	111.6102
852	111	1405	2	77.9661	0	18	77.9661	155.9322
853	111	1406	10	2.1186	0	18	2.1186	21.186
854	111	1407	3	16.0169	0	18	16.0169	48.0507
855	111	1408	2	31.3559	0	18	31.3559	62.7118
856	111	1409	2	4.1525	0	18	4.1525	8.305
857	111	734	1	0	0	18	0	0
858	111	1159	1	0	0	18	0	0
859	111	1350	1	0	0	18	0	0
860	111	1349	1	0	0	18	0	0
861	111	1348	1	0	0	18	0	0
862	111	1347	1	0	0	18	0	0
863	111	1319	1	0	0	18	0	0
864	111	1225	1	0	0	18	0	0
865	111	1346	1	0	0	18	0	0
866	111	1359	50	0	0	18	0	0
867	111	1334	1	0	0	18	0	0
868	111	1340	1	0	0	18	0	0
869	111	1329	1	0	0	18	0	0
870	111	1206	1	0	0	18	0	0
871	111	1158	1	0	0	18	0	0
872	111	1343	1	0	0	18	0	0
873	111	1254	1	0	0	18	0	0
874	111	1344	1	0	0	18	0	0
875	111	1345	1	0	0	18	0	0
876	112	1098	1	88.1356	0	18	88.1356	88.1356
877	112	1094	1	88.1356	0	18	88.1356	88.1356
878	112	1095	1.5	29.378	0	18	29.378	44.067
879	112	1072	2	6.7797	0	18	6.7797	13.5594
880	112	1073	6	1.2712	0	18	1.2712	7.6272
881	112	1089	4	3.3898	0	18	3.3898	13.5592
882	112	1090	10	1.6949	0	18	1.6949	16.949
883	112	1099	2	25.4237	0	18	25.4237	50.8474
884	112	1096	2	15.2542	0	18	15.2542	30.5084
885	112	1097	2	38.1356	0	18	38.1356	76.2712
886	112	1091	1	6.7797	0	18	6.7797	6.7797
887	112	1092	2	3.3898	0	18	3.3898	6.7796
888	112	1074	3	1.2712	0	18	1.2712	3.8136
889	112	1075	5	1.2712	0	18	1.2712	6.356
890	112	1076	1	8.4746	0	18	8.4746	8.4746
891	112	1093	1	27.1186	0	18	27.1186	27.1186
892	112	1071	3	33.8983	0	18	33.8983	101.6949
893	113	1098	1	88.1356	0	18	88.1356	88.1356
894	113	1094	1	88.1356	0	18	88.1356	88.1356
895	113	1095	1.5	29.378	0	18	29.378	44.067
896	113	1072	2	6.7797	0	18	6.7797	13.5594
897	113	1073	6	1.2712	0	18	1.2712	7.6272
898	113	1089	4	3.3898	0	18	3.3898	13.5592
899	113	1090	10	1.6949	0	18	1.6949	16.949
900	113	1099	2	25.4237	0	18	25.4237	50.8474
901	113	1096	2	15.2542	0	18	15.2542	30.5084
902	113	1097	2	38.1356	0	18	38.1356	76.2712
903	113	1091	1	6.7797	0	18	6.7797	6.7797
904	113	1092	2	3.3898	0	18	3.3898	6.7796
905	113	1074	3	1.2712	0	18	1.2712	3.8136
906	113	1075	5	1.2712	0	18	1.2712	6.356
907	113	1076	1	8.4746	0	18	8.4746	8.4746
908	113	1093	1	27.1186	0	18	27.1186	27.1186
909	113	1071	3	33.8983	0	18	33.8983	101.6949
910	113	1104	2	0	0	18	0	0
911	114	872	1	0	0	18	0	0
912	115	58	1	0	0	18	0	0
913	115	55	2	0	0	18	0	0
914	116	1186	1	0	0	18	0	0
915	116	1250	1	0	0	18	0	0
916	117	3	4	0	0	18	0	0
917	117	705	2	3.3051	0	18	3.3051	6.6102
918	117	703	2	3.3051	0	18	3.3051	6.6102
919	117	1000	10	8.6864	0	18	8.6864	86.864
920	118	1414	39	0	0	18	0	0
921	118	1413	2	0	0	18	0	0
922	119	1414	2	2.9661	0	18	2.9661	5.9322
923	119	1412	1	11.0169	0	18	11.0169	11.0169
924	119	1411	1	12.7119	0	18	12.7119	12.7119
925	120	1414	40	0.1447	0	18	0.1447	5.788
926	120	1413	2	0	0	18	0	0
927	120	1412	1	11.0169	0	18	11.0169	11.0169
928	120	1411	1	12.7119	0	18	12.7119	12.7119
929	121	978	1	0	0	18	0	0
930	122	962	1	0	0	18	0	0
931	122	984	1	0	0	18	0	0
932	123	707	1	0	0	18	0	0
933	124	976	1	0	0	18	0	0
934	124	1212	1	0	0	18	0	0
935	125	1419	4	25.4237	0	18	25.4237	101.6948
936	126	1416	7	7.4576	0	18	7.4576	52.2032
937	127	1416	2	7.8814	0	18	7.8814	15.7628
938	128	1417	25	0.3898	0	18	0.3898	9.745
939	128	1418	1	3.4746	0	18	3.4746	3.4746
940	129	1415	20	0.8475	0	18	0.8475	16.95
941	130	1410	1	266.9492	0	18	266.9492	266.9492
942	131	1420	28	34.7458	0	18	34.7458	972.8824
943	132	1420	28	34.7458	0	18	34.7458	972.8824
944	133	1410	1	266.9492	0	18	266.9492	266.9492
945	134	1416	9	7.5518	0	18	7.5518	67.9662
946	135	1417	15	0.3898	0	18	0.3898	5.847
947	135	1418	1	3.4746	0	18	3.4746	3.4746
948	136	3	3	0	0	18	0	0
949	136	50	1	0	0	18	0	0
950	136	1001	2	0.8651	0	18	0.8651	1.7302
951	136	9	1	0	0	18	0	0
952	137	90	4	0	0	18	0	0
953	138	1415	20	0.8475	0	18	0.8475	16.95
954	139	1419	4	25.4237	0	18	25.4237	101.6948
955	140	1411	1	0	0	18	0	0
956	140	1412	0.75	0	0	18	0	0
957	141	1000	5	8.6864	0	18	8.6864	43.432
958	142	1421	1	5.5085	0	18	5.5085	5.5085
959	143	1421	1	5.5085	0	18	5.5085	5.5085
960	144	1005	10	18.7288	0	18	18.7288	187.288
961	144	1006	20	9.3644	0	18	9.3644	187.288
962	145	1422	1	0	0	18	0	0
963	145	1413	1	0	0	18	0	0
964	145	1414	39	0	0	18	0	0
965	146	1424	4	14.8093	0	18	14.8093	59.2372
966	146	1423	8	2.9551	0	18	2.9551	23.6408
967	147	1423	6	2.9551	0	18	2.9551	17.7306
968	148	700	1	3.2882	0	18	3.2882	3.2882
969	148	1000	2	8.6864	0	18	8.6864	17.3728
970	148	10	1	0.9746	0	18	0.9746	0.9746
971	149	1425	1	279.661	0	18	279.661	279.661
972	150	1425	1	279.661	0	18	279.661	279.661
973	151	1426	1	42.3729	0	18	42.3729	42.3729
974	152	1426	1	42.3729	0	18	42.3729	42.3729
975	153	1459	1	0	0	18	0	0
976	153	1458	1	0	0	18	0	0
977	153	1457	1	0	0	18	0	0
978	153	1456	1	0	0	18	0	0
979	153	1455	1	0	0	18	0	0
980	153	1454	1	0	0	18	0	0
981	153	1453	1	0	0	18	0	0
982	153	1452	1	0	0	18	0	0
983	153	1451	1	0	0	18	0	0
984	153	4	50	0	0	18	0	0
985	153	7	1	0	0	18	0	0
986	153	20	1	0	0	18	0	0
987	153	45	10	0	0	18	0	0
988	153	1003	1	0	0	18	0	0
989	153	77	3	0	0	18	0	0
990	153	1430	1	0	0	18	0	0
991	153	1431	1	0	0	18	0	0
992	153	1432	1	0	0	18	0	0
993	153	1433	1	0	0	18	0	0
994	153	1434	2	0	0	18	0	0
995	153	1435	1	0	0	18	0	0
996	153	1436	1	0	0	18	0	0
997	153	1437	1	0	0	18	0	0
998	153	1438	1	0	0	18	0	0
999	153	1439	1	0	0	18	0	0
1000	153	1440	1	0	0	18	0	0
1001	153	1441	1	0	0	18	0	0
1002	153	1442	1	0	0	18	0	0
1003	153	1443	1	0	0	18	0	0
1004	153	1444	2	0	0	18	0	0
1005	153	1445	1	0	0	18	0	0
1006	153	1446	1	0	0	18	0	0
1007	153	1447	1	0	0	18	0	0
1008	153	1448	1	0	0	18	0	0
1009	153	83	1	0	0	18	0	0
1010	153	85	1	0	0	18	0	0
1011	153	87	1	0	0	18	0	0
1012	153	1427	3	0	0	18	0	0
1013	153	1428	1	0	0	18	0	0
1014	153	1429	1	0	0	18	0	0
1015	154	734	1	0	0	18	0	0
1016	154	733	1	0	0	18	0	0
1017	154	1462	1	0	0	18	0	0
1018	154	1461	1	0	0	18	0	0
1019	154	1460	1	0	0	18	0	0
1020	155	1470	1	0	0	18	0	0
1021	155	1464	1	0	0	18	0	0
1022	155	1471	1	0	0	18	0	0
1023	155	1012	2	0	0	18	0	0
1024	155	1465	1	0	0	18	0	0
1025	155	1472	1	0	0	18	0	0
1026	155	1473	1	0	0	18	0	0
1027	155	1474	1	0	0	18	0	0
1028	155	1475	1	0	0	18	0	0
1029	155	1476	1	0	0	18	0	0
1030	155	1477	1	0	0	18	0	0
1031	155	1478	1	0	0	18	0	0
1032	155	1479	1	0	0	18	0	0
1033	155	1466	1	0	0	18	0	0
1034	155	1485	1	0	0	18	0	0
1035	155	1486	2	0	0	18	0	0
1036	155	1480	1	0	0	18	0	0
1037	155	1481	1	0	0	18	0	0
1038	155	1482	1	0	0	18	0	0
1039	155	1483	1	0	0	18	0	0
1040	155	1484	1	0	0	18	0	0
1041	155	1487	1	0	0	18	0	0
1042	155	1488	1	0	0	18	0	0
1043	155	1489	1	0	0	18	0	0
1044	155	1490	6	0	0	18	0	0
1045	155	1467	1	0	0	18	0	0
1046	155	1468	1	0	0	18	0	0
1047	155	1463	0.5	0	0	18	0	0
1048	155	1469	1	0	0	18	0	0
1049	156	1498	2	0	0	18	0	0
1050	156	1497	6	0	0	18	0	0
1051	156	1496	1	0	0	18	0	0
1052	156	1495	5	0	0	18	0	0
1053	156	1494	3	0	0	18	0	0
1054	156	1493	14	0	0	18	0	0
1055	156	1492	5	0	0	18	0	0
1056	156	1491	15	0	0	18	0	0
1057	157	1491	13	0	0	18	0	0
1058	157	1493	13	0	0	18	0	0
1059	158	1501	1	0	0	18	0	0
1060	158	1500	1	0	0	18	0	0
1061	158	1499	3	0	0	18	0	0
1062	159	1502	1	5.5085	0	18	5.5085	5.5085
1063	160	1504	1	12.6271	0	18	12.6271	12.6271
1064	160	1503	1	59.2373	0	18	59.2373	59.2373
1065	161	1503	1	59.2373	0	18	59.2373	59.2373
1066	161	1504	1	12.6271	0	18	12.6271	12.6271
1067	162	1502	1	5.5085	0	18	5.5085	5.5085
1068	163	1504	1	0	0	18	0	0
1069	163	1503	1	0	0	18	0	0
1070	164	1043	3	0	0	18	0	0
1071	165	1506	1	3.3898	0	18	3.3898	3.3898
1072	165	1505	1	5.9322	0	18	5.9322	5.9322
1073	166	1507	4	211.8729	0	18	211.8729	847.4916
1074	167	903	1	15.2542	0	18	15.2542	15.2542
1075	167	940	1	15.2542	0	18	15.2542	15.2542
1076	167	915	2	3.6723	0	18	3.6723	7.3446
1077	167	1045	1	0	0	18	0	0
1078	168	87	1	11.3898	0	18	11.3898	11.3898
1079	168	85	1	3.3246	0	18	3.3246	3.3246
1080	168	1045	1	0	0	18	0	0
1081	168	915	2	3.6723	0	18	3.6723	7.3446
1082	168	901	1	11.3305	0	18	11.3305	11.3305
1083	168	98	1	0	0	18	0	0
1084	168	94	1	0	0	18	0	0
1085	168	96	1	0	0	18	0	0
1086	169	978	1	0	0	18	0	0
1087	169	976	1	0	0	18	0	0
1088	170	3	6	0	0	18	0	0
1089	170	43	1	0	0	18	0	0
1090	170	61	10	0	0	18	0	0
1091	171	915	2	3.6723	0	18	3.6723	7.3446
1092	171	733	1	0	0	18	0	0
1093	171	734	1	0	0	18	0	0
1094	171	900	3	2.2881	0	18	2.2881	6.8643
1095	171	96	2	0	0	18	0	0
1096	171	940	1	15.2542	0	18	15.2542	15.2542
1097	171	901	1	11.3305	0	18	11.3305	11.3305
1098	172	90	4	0	0	18	0	0
1099	173	77	2	0	0	18	0	0
1100	174	77	1	0	0	18	0	0
1101	175	1512	1	63.5593	0	18	63.5593	63.5593
1102	175	1511	1	10.1695	0	18	10.1695	10.1695
1103	176	1510	1	15.2542	0	18	15.2542	15.2542
1104	177	1059	3	2.1186	0	18	2.1186	6.3558
1105	178	1509	1	33.8983	0	18	33.8983	33.8983
1106	179	1508	1	169.4915	0	18	169.4915	169.4915
1107	180	978	1	0	0	18	0	0
1108	180	976	1	0	0	18	0	0
1109	181	1513	70	5.9322	0	18	5.9322	415.254
1110	182	1514	3	25	0	18	25	75
1111	183	1516	11	30	0	18	30	330
1112	183	1515	3	75	0	18	75	225
1113	184	1396	2	109.322	0	18	109.322	218.644
1114	185	1399	27	157.4153	0	18	157.4153	4250.213
1115	185	1517	1	57.5424	0	18	57.5424	57.5424
1116	185	1518	5	38.0508	0	18	38.0508	190.254
1117	185	1519	5	10.0847	0	18	10.0847	50.4235
1118	185	1520	4	10.9322	0	18	10.9322	43.7288
1119	185	1420	1	36.8644	0	18	36.8644	36.8644
1120	186	1420	11	36.8644	0	18	36.8644	405.5084
1121	186	1401	6	10.0847	0	18	10.0847	60.5082
1122	186	1521	8	16.8644	0	18	16.8644	134.9152
1123	187	60	2	0	0	18	0	0
1124	188	25	3	0	0	18	0	0
1125	189	1514	3	25	0	18	25	75
1126	189	1516	11	30	0	18	30	330
1127	189	1515	3	75	0	18	75	225
1128	189	1399	27	157.4153	0	18	157.4153	4250.213
1129	189	1513	70	5.9322	0	18	5.9322	415.254
1130	189	1396	2	109.322	0	18	109.322	218.644
1131	190	1521	8	16.8644	0	18	16.8644	134.9152
1132	190	1520	4	10.9322	0	18	10.9322	43.7288
1133	190	1519	5	10.0847	0	18	10.0847	50.4235
1134	190	1401	6	10.0847	0	18	10.0847	60.5082
1135	190	1517	1	57.5424	0	18	57.5424	57.5424
1136	190	1518	5	38.0508	0	18	38.0508	190.254
1137	190	1420	12	36.8644	0	18	36.8644	442.3728
1138	191	1507	4	211.8729	0	18	211.8729	847.4916
1139	192	1510	1	15.2542	0	18	15.2542	15.2542
1140	192	1511	1	10.1695	0	18	10.1695	10.1695
1141	192	1512	1	63.5593	0	18	63.5593	63.5593
1142	193	90	40	8.2627	0	18	8.2627	330.508
1143	194	1522	1	152.5424	0	18	152.5424	152.5424
1144	195	1523	2	12.7119	0	18	12.7119	25.4238
1145	196	1096	1	16.9492	0	18	16.9492	16.9492
1146	196	1524	1	4.661	0	18	4.661	4.661
1147	197	1525	1	9.322	0	18	9.322	9.322
1148	198	1526	1	76.2712	0	18	76.2712	76.2712
1149	199	1531	30	5.9322	0	18	5.9322	177.966
1150	199	1530	1	6.7797	0	18	6.7797	6.7797
1151	200	1527	2	44.661	0	18	44.661	89.322
1152	200	1528	2	73.1356	0	18	73.1356	146.2712
1153	200	1529	2	183.5593	0	18	183.5593	367.1186
1154	201	1514	1	25	0	18	25	25
1155	202	1533	1	97.3729	0	18	97.3729	97.3729
1156	202	1532	4	27.0339	0	18	27.0339	108.1356
1157	203	1534	4	14.322	0	18	14.322	57.288
1158	204	1000	2	8.6864	0	18	8.6864	17.3728
1159	204	51	1	0	0	18	0	0
1160	204	709	2	0.8475	0	18	0.8475	1.695
1161	204	10	1	0.9746	0	18	0.9746	0.9746
1162	205	1537	1	444.9153	0	18	444.9153	444.9153
1163	205	1536	1	444.9153	0	18	444.9153	444.9153
1164	205	1535	1	444.9153	0	18	444.9153	444.9153
1165	206	1537	1	444.9153	0	18	444.9153	444.9153
1166	206	1536	1	444.9153	0	18	444.9153	444.9153
1167	206	1535	1	444.9153	0	18	444.9153	444.9153
1168	207	1538	6	7.2034	0	18	7.2034	43.2204
1169	207	940	3	15.2542	0	18	15.2542	45.7626
1170	207	1429	3	8.4746	0	18	8.4746	25.4238
1171	208	78	1	5.5084	0	18	5.5084	5.5084
1172	208	903	1	15.2542	0	18	15.2542	15.2542
1173	208	734	1	0	0	18	0	0
1174	208	900	3	2.2881	0	18	2.2881	6.8643
1175	208	940	1	15.2542	0	18	15.2542	15.2542
1176	208	1538	2	7.2034	0	18	7.2034	14.4068
1177	209	987	1	27.9661	0	18	27.9661	27.9661
1178	209	986	1	27.9661	0	18	27.9661	27.9661
1179	209	985	1	27.9661	0	18	27.9661	27.9661
1180	209	984	1	27.9661	0	18	27.9661	27.9661
1181	210	987	1	27.9661	0	18	27.9661	27.9661
1182	210	986	1	13.9831	0	18	13.9831	13.9831
1183	210	985	1	13.9831	0	18	13.9831	13.9831
1184	210	984	1	27.9661	0	18	27.9661	27.9661
1185	211	1404	5	30.0847	0	18	30.0847	150.4235
1186	211	1539	1	61.0169	0	18	61.0169	61.0169
1187	211	1096	3	13.5593	0	18	13.5593	40.6779
1188	211	1540	1	8.4746	0	18	8.4746	8.4746
1189	212	1541	3	72.0339	0	18	72.0339	216.1017
1190	213	1541	1	72.0339	0	18	72.0339	72.0339
1191	214	1404	5	30.0847	0	18	30.0847	150.4235
1192	214	1541	4	72.0339	0	18	72.0339	288.1356
1193	214	1539	1	61.0169	0	18	61.0169	61.0169
1194	214	1096	3	14.4068	0	18	14.4068	43.2204
1195	214	1540	1	8.4746	0	18	8.4746	8.4746
1196	214	1303	1	0	0	18	0	0
1197	214	1244	1	0	0	18	0	0
1198	214	1259	1	0	0	18	0	0
1199	214	63	1	0	0	18	0	0
1200	214	1263	1	0	0	18	0	0
1201	214	1205	1	0	0	18	0	0
1202	214	1278	1	0	0	18	0	0
1203	215	58	1	0	0	18	0	0
1204	216	1514	1	25	0	18	25	25
1205	216	1531	30	5.9322	0	18	5.9322	177.966
1206	216	1530	1	6.7797	0	18	6.7797	6.7797
1207	217	1533	1	97.3729	0	18	97.3729	97.3729
1208	217	1532	4	27.0339	0	18	27.0339	108.1356
1209	217	1529	2	183.5593	0	18	183.5593	367.1186
1210	217	1528	2	73.1356	0	18	73.1356	146.2712
1211	217	1527	2	44.661	0	18	44.661	89.322
1212	217	1526	1	76.2712	0	18	76.2712	76.2712
1213	217	1522	1	152.5424	0	18	152.5424	152.5424
1214	218	1525	1	9.322	0	18	9.322	9.322
1215	218	1524	1	4.661	0	18	4.661	4.661
1216	218	1523	2	12.7119	0	18	12.7119	25.4238
1217	218	1096	1	14.4068	0	18	14.4068	14.4068
1218	218	60	4	0	0	18	0	0
1219	218	1059	3	2.1186	0	18	2.1186	6.3558
1220	219	90	8	7.5115	0	18	7.5115	60.092
1221	220	1226	1	0	0	18	0	0
1222	221	90	4	7.5115	0	18	7.5115	30.046
1223	222	3	9	0	0	18	0	0
1224	222	691	10	0	0	18	0	0
1225	222	9	4	0	0	18	0	0
1226	223	1544	3	0	0	18	0	0
1227	223	1542	1	0	0	18	0	0
1228	223	1547	1	0	0	18	0	0
1229	223	1548	1	0	0	18	0	0
1230	223	1549	1	0	0	18	0	0
1231	223	1546	1	0	0	18	0	0
1232	223	1545	1	0	0	18	0	0
1233	223	1550	1	0	0	18	0	0
1234	224	3	2	0	0	18	0	0
1235	224	703	0.5	3.3051	0	18	3.3051	1.65255
1236	225	1000	3	8.6864	0	18	8.6864	26.0592
1237	225	1003	4	3.6425	0	18	3.6425	14.57
1238	225	49	1	0	0	18	0	0
1239	225	39	1	0	0	18	0	0
1240	225	630	4	0	0	18	0	0
1241	225	1002	3	0.3027	0	18	0.3027	0.9081
1242	226	1427	3	0	0	18	0	0
1243	226	96	2	0	0	18	0	0
1244	226	900	3	2.2881	0	18	2.2881	6.8643
1245	226	78	1	5.5084	0	18	5.5084	5.5084
1246	226	940	1	15.2542	0	18	15.2542	15.2542
1247	226	83	2	0	0	18	0	0
1248	226	85	3	3.3246	0	18	3.3246	9.9738
1249	226	735	1	2.5762	0	18	2.5762	2.5762
1250	226	98	1	0	0	18	0	0
1251	226	901	1	11.3305	0	18	11.3305	11.3305
1252	226	1547	1	0	0	18	0	0
1253	226	94	1	0	0	18	0	0
1254	226	1045	1	0	0	18	0	0
1255	226	90	4	7.5115	0	18	7.5115	30.046
1256	227	90	4	7.5115	0	18	7.5115	30.046
1257	228	970	1	74.5763	0	18	74.5763	74.5763
1258	228	969	1	33.8983	0	18	33.8983	33.8983
1259	229	1394	6	8.4068	0	18	8.4068	50.4408
1260	230	1553	1	3.8136	0	18	3.8136	3.8136
1261	230	1552	25	0.5763	0	18	0.5763	14.4075
1262	230	1551	6	11.0169	0	18	11.0169	66.1014
1263	231	1554	1	42.3729	0	18	42.3729	42.3729
1264	232	1003	12	3.6425	0	18	3.6425	43.71
1265	232	709	1	0.8475	0	18	0.8475	0.8475
1266	232	51	2	0	0	18	0	0
1267	232	50	2	0	0	18	0	0
1268	232	27	1	0	0	18	0	0
1269	232	1000	6	8.6864	0	18	8.6864	52.1184
1270	232	43	1	0	0	18	0	0
1271	233	1555	8	21.1864	0	18	21.1864	169.4912
1272	234	1556	2	29.661	0	18	29.661	59.322
1273	234	1557	6	4.2373	0	18	4.2373	25.4238
1274	235	1513	1	745.7627	0	18	745.7627	745.7627
1275	236	1558	2	24.4915	0	18	24.4915	48.983
1276	236	1559	4	10.5932	0	18	10.5932	42.3728
1277	236	1560	3	84.661	0	18	84.661	253.983
1278	236	1561	6	5.5085	0	18	5.5085	33.051
1279	237	1559	11	5.5085	0	18	5.5085	60.5935
1280	238	1562	1	38.1356	0	18	38.1356	38.1356
1281	238	1563	1	42.3729	0	18	42.3729	42.3729
1282	239	1564	2	22.8814	0	18	22.8814	45.7628
1283	240	1565	2	5.2542	0	18	5.2542	10.5084
1284	241	1417	25	0.3898	0	18	0.3898	9.745
1285	241	1566	10	0.678	0	18	0.678	6.78
1286	242	1417	20	0.3898	0	18	0.3898	7.796
1287	243	17	1	2.0339	0	18	2.0339	2.0339
1288	243	16	1	2.0339	0	18	2.0339	2.0339
1289	243	41	1	0	0	18	0	0
1290	243	997	1	2.2203	0	18	2.2203	2.2203
1291	243	50	1	0	0	18	0	0
1292	243	1565	1	5.2542	0	18	5.2542	5.2542
1293	243	706	1	0	0	18	0	0
1294	243	6	1	0	0	18	0	0
1295	243	9	1	0	0	18	0	0
1296	243	709	1	0.8475	0	18	0.8475	0.8475
1297	244	1575	1	0	0	18	0	0
1298	244	1574	1	0	0	18	0	0
1299	244	1573	1	0	0	18	0	0
1300	244	1572	1	0	0	18	0	0
1301	244	1571	1	0	0	18	0	0
1302	244	1570	1	0	0	18	0	0
1303	245	1000	4	8.6864	0	18	8.6864	34.7456
1304	245	90	4	7.5115	0	18	7.5115	30.046
1305	245	86	6	0.983	0	18	0.983	5.898
1306	245	78	1	5.5084	0	18	5.5084	5.5084
1307	245	735	1	2.5762	0	18	2.5762	2.5762
1308	246	1000	5	8.6864	0	18	8.6864	43.432
1309	246	1003	5	3.6425	0	18	3.6425	18.2125
1310	246	62	4	0	0	18	0	0
1311	247	1000	10	8.6864	0	18	8.6864	86.864
1312	248	1394	6	8.4068	0	18	8.4068	50.4408
1313	248	1560	3	84.661	0	18	84.661	253.983
1314	248	1558	2	24.4915	0	18	24.4915	48.983
1315	248	1555	8	21.1864	0	18	21.1864	169.4912
1316	248	1556	2	29.661	0	18	29.661	59.322
1317	248	1513	1	745.7627	0	18	745.7627	745.7627
1318	248	1557	6	4.2373	0	18	4.2373	25.4238
1319	249	1561	6	5.5085	0	18	5.5085	33.051
1320	249	1559	15	6.8644	0	18	6.8644	102.966
1321	249	1564	2	22.8814	0	18	22.8814	45.7628
1322	249	1563	1	42.3729	0	18	42.3729	42.3729
1323	249	1562	1	38.1356	0	18	38.1356	38.1356
1324	250	90	4	7.5115	0	18	7.5115	30.046
1325	251	982	1	0	0	18	0	0
1326	252	1576	4	3.3898	0	18	3.3898	13.5592
1327	253	1577	1	13.9831	0	18	13.9831	13.9831
1328	253	1417	100	0.3898	0	18	0.3898	38.98
1329	254	1579	10	0.4237	0	18	0.4237	4.237
1330	254	1578	50	0.3153	0	18	0.3153	15.765
1331	254	1580	6	8.8983	0	18	8.8983	53.3898
1332	255	50	3	0	0	18	0	0
1333	255	15	1	1.6949	0	18	1.6949	1.6949
1334	255	15	1	1.6949	0	18	1.6949	1.6949
1335	255	13	1	1.4528	0	18	1.4528	1.4528
1336	255	1002	3	0.3027	0	18	0.3027	0.9081
1337	255	1578	3	0.3153	0	18	0.3153	0.9459
1338	255	1580	2	8.8983	0	18	8.8983	17.7966
1339	255	46	1	0	0	18	0	0
1340	255	693	3	0	0	18	0	0
1341	255	24	1	0	0	18	0	0
1342	256	1577	1	13.9831	0	18	13.9831	13.9831
1343	256	20	3	0	0	18	0	0
1344	257	1000	2	8.6864	0	18	8.6864	17.3728
1345	257	63	2	0	0	18	0	0
1346	257	709	2	0.8475	0	18	0.8475	1.695
1347	257	1578	2	0.3153	0	18	0.3153	0.6306
1348	257	1002	2	0.3027	0	18	0.3027	0.6054
1349	257	1580	3	8.8983	0	18	8.8983	26.6949
1350	257	1551	6	11.0169	0	18	11.0169	66.1014
1351	257	1003	12	3.6425	0	18	3.6425	43.71
1352	257	1553	1	3.8136	0	18	3.8136	3.8136
1353	257	65	2	0	0	18	0	0
1354	257	1565	1	5.2542	0	18	5.2542	5.2542
1355	257	28	2	0	0	18	0	0
1356	257	26	2	0	0	18	0	0
1357	257	1552	6	0.5763	0	18	0.5763	3.4578
1358	257	38	2	0	0	18	0	0
1359	257	1566	10	0.678	0	18	0.678	6.78
1360	258	703	0.5	3.3051	0	18	3.3051	1.65255
1361	259	1581	1	114.4068	0	18	114.4068	114.4068
1362	260	1581	1	114.4068	0	18	114.4068	114.4068
1363	261	1005	10	18.7288	0	18	18.7288	187.288
1364	261	1006	20	9.3644	0	18	9.3644	187.288
1365	262	940	1	15.2542	0	18	15.2542	15.2542
1366	262	735	1	2.5762	0	18	2.5762	2.5762
1367	262	903	1	15.2542	0	18	15.2542	15.2542
1368	262	1576	2	3.3898	0	18	3.3898	6.7796
1369	262	901	1	11.3305	0	18	11.3305	11.3305
1370	262	1429	1	6.3559	0	18	6.3559	6.3559
1371	263	1000	6	8.6864	0	18	8.6864	52.1184
1372	264	1586	1	30.5085	0	18	30.5085	30.5085
1373	264	1585	1	19.9153	0	18	19.9153	19.9153
1374	264	1584	1	30.5085	0	18	30.5085	30.5085
1375	264	1583	1	30.5085	0	18	30.5085	30.5085
1376	264	1582	1	19.9153	0	18	19.9153	19.9153
1377	265	1585	1	19.9153	0	18	19.9153	19.9153
1378	265	1584	1	30.5085	0	18	30.5085	30.5085
1379	265	1583	1	30.5085	0	18	30.5085	30.5085
1380	265	1582	1	19.9153	0	18	19.9153	19.9153
1381	266	23	2	0	0	18	0	0
1382	266	46	1	0	0	18	0	0
1383	266	50	2	0	0	18	0	0
1384	266	20	2	0	0	18	0	0
1385	266	693	1	0	0	18	0	0
1386	266	7	1	0	0	18	0	0
1387	267	1429	1	6.3559	0	18	6.3559	6.3559
1388	268	999	1	0.9161	0	18	0.9161	0.9161
1389	269	1000	3	8.6864	0	18	8.6864	26.0592
1390	270	1003	3	3.6425	0	18	3.6425	10.9275
1391	271	1003	7	3.6425	0	18	3.6425	25.4975
1392	271	994	1	7.9661	0	18	7.9661	7.9661
1393	271	706	1	0	0	18	0	0
1394	271	6	1	0	0	18	0	0
1395	271	691	12	0	0	18	0	0
1396	271	51	2	0	0	18	0	0
1397	271	27	1	0	0	18	0	0
1398	272	90	4	7.5115	0	18	7.5115	30.046
1399	273	703	1	3.3051	0	18	3.3051	3.3051
1400	273	45	3	0	0	18	0	0
1401	273	1579	2	0.4237	0	18	0.4237	0.8474
1402	273	1578	2	0.3153	0	18	0.3153	0.6306
1403	273	1002	2	0.3027	0	18	0.3027	0.6054
1404	273	11	1	1.6949	0	18	1.6949	1.6949
1405	273	19	1	2.0339	0	18	2.0339	2.0339
1406	273	18	1	2.0339	0	18	2.0339	2.0339
1407	273	17	1	2.0339	0	18	2.0339	2.0339
1408	273	16	1	2.0339	0	18	2.0339	2.0339
1409	273	707	1	0	0	18	0	0
1410	273	20	3	0	0	18	0	0
1411	273	23	1	0	0	18	0	0
1412	273	50	1	0	0	18	0	0
1413	274	940	1	15.2542	0	18	15.2542	15.2542
1414	274	735	1	2.5762	0	18	2.5762	2.5762
1415	274	79	2	0	0	18	0	0
1416	274	80	2	0	0	18	0	0
1417	274	734	1	0	0	18	0	0
1418	274	902	2	2.5424	0	18	2.5424	5.0848
1419	275	1000	2	8.6864	0	18	8.6864	17.3728
1420	275	50	1	0	0	18	0	0
1421	275	995	1	3.5169	0	18	3.5169	3.5169
1422	275	1432	1	0	0	18	0	0
1423	275	1003	2	3.6425	0	18	3.6425	7.285
1424	275	25	1	0	0	18	0	0
1425	275	994	1	7.9661	0	18	7.9661	7.9661
1426	276	103	12	0	0	18	0	0
1427	277	1006	44	9.3644	0	18	9.3644	412.0336
1428	277	1005	22	18.7288	0	18	18.7288	412.0336
1429	278	1155	1	0	0	18	0	0
1430	279	1590	1	402.5424	0	18	402.5424	402.5424
1431	279	1589	1	792.3729	0	18	792.3729	792.3729
1432	279	1588	1	792.3729	0	18	792.3729	792.3729
1433	279	1587	1	677.1186	0	18	677.1186	677.1186
1434	280	1590	1	402.5424	0	18	402.5424	402.5424
1435	280	1589	1	792.3729	0	18	792.3729	792.3729
1436	280	1588	1	792.3729	0	18	792.3729	792.3729
1437	280	1587	1	677.1186	0	18	677.1186	677.1186
1438	281	1592	2	8.4746	0	18	8.4746	16.9492
1439	281	1591	3	12.7119	0	18	12.7119	38.1357
1440	282	1592	1	8.4746	0	18	8.4746	8.4746
1441	283	1389	3	295.7627	0	18	295.7627	887.2881
1442	284	1393	5	202.3898	0	18	202.3898	1011.949
1443	284	1390	3	59.2373	0	18	59.2373	177.7119
1444	285	1594	40.32	31.3559	0	18	31.3559	1264.2699
1445	285	1593	12.96	17.6695	0	18	17.6695	228.99672
1446	286	872	1	0	0	18	0	0
1447	287	872	1	0	0	18	0	0
1448	288	1595	1	0	0	18	0	0
1449	289	1595	1	0	0	18	0	0
1450	289	758	1	0	0	18	0	0
1451	290	987	1	27.9661	0	18	27.9661	27.9661
1452	291	987	1	27.9661	0	18	27.9661	27.9661
1453	292	970	2	37.2882	0	18	37.2882	74.5764
1454	293	1000	6	8.6864	0	18	8.6864	52.1184
1455	293	703	1	3.3051	0	18	3.3051	3.3051
1456	293	22	4	0	0	18	0	0
1457	293	20	6	0	0	18	0	0
1458	293	34	1	0	0	18	0	0
1459	293	1003	12	3.6425	0	18	3.6425	43.71
1460	293	996	2	2.7034	0	18	2.7034	5.4068
1461	294	1113	2	0	0	18	0	0
1462	294	1101	3	0	0	18	0	0
1463	295	18	1	2.0339	0	18	2.0339	2.0339
1464	295	16	1	2.0339	0	18	2.0339	2.0339
1465	296	940	2	15.2542	0	18	15.2542	30.5084
1466	297	940	1	15.2542	0	18	15.2542	15.2542
1467	298	950	1	0	0	18	0	0
1468	298	952	1	0	0	18	0	0
1469	298	949	1	0	0	18	0	0
1470	299	850	1	0	0	18	0	0
1471	300	1006	8	9.3644	0	18	9.3644	74.9152
1472	300	1005	4	18.7288	0	18	18.7288	74.9152
1473	301	1000	2	8.6864	0	18	8.6864	17.3728
1474	302	1000	4	8.6864	0	18	8.6864	34.7456
1475	303	1045	1	0	0	18	0	0
1476	303	940	1	15.2542	0	18	15.2542	15.2542
1477	303	83	1	0	0	18	0	0
1478	303	735	1	2.5762	0	18	2.5762	2.5762
1479	303	900	3	2.2881	0	18	2.2881	6.8643
1480	303	1429	2	6.3559	0	18	6.3559	12.7118
1481	304	1000	6	8.6864	0	18	8.6864	52.1184
1482	304	45	2	0	0	18	0	0
1483	304	10	1	0.9746	0	18	0.9746	0.9746
1484	305	900	3	2.2881	0	18	2.2881	6.8643
1485	306	40	1	0	0	18	0	0
1486	307	86	6	0.983	0	18	0.983	5.898
1487	308	86	6	0.983	0	18	0.983	5.898
\.


--
-- TOC entry 5236 (class 0 OID 17528)
-- Dependencies: 246
-- Data for Name: permisos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.permisos (id, modulo, accion, descripcion) FROM stdin;
1	dashboard	ver	Ver el dashboard
2	productos	ver	Ver lista de productos
3	productos	crear	Crear productos
4	productos	editar	Editar productos
5	productos	eliminar	Eliminar productos
6	terceros	ver	Ver directorio
7	terceros	crear	Crear terceros
8	terceros	editar	Editar terceros
9	terceros	eliminar	Eliminar terceros
10	movimientos	ver	Ver movimientos
11	movimientos	crear	Crear movimientos
12	movimientos	editar	Editar movimientos en borrador
13	movimientos	eliminar	Anular movimientos
14	kardex	ver	Ver kardex
15	centros_costo	ver	Ver centros de costo
16	centros_costo	crear	Crear centros de costo
17	centros_costo	editar	Editar centros de costo
18	centros_costo	eliminar	Eliminar centros de costo
19	usuarios	ver	Ver usuarios del sistema
20	usuarios	crear	Crear usuarios
21	usuarios	editar	Editar usuarios
22	usuarios	eliminar	Desactivar usuarios
23	roles	ver	Ver roles
24	roles	crear	Crear roles
25	roles	editar	Editar roles y sus permisos
26	roles	eliminar	Eliminar roles
\.


--
-- TOC entry 5214 (class 0 OID 17243)
-- Dependencies: 224
-- Data for Name: productos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.productos (id, codigo, nombre, unidad_medida, tipo_mercaderia, stock_actual, costo_promedio, stock_minimo, codigo_existencia_sunat) FROM stdin;
1011	OTR00005	ORGANIZADOR CON DIVISIONES PARA ESCRITORIO	UND	OTROS	1	0	0	12
1303	GRE00204	PISTOLA DE SILICONA (N° G0011)	UND	INVENTARIO GRECIA	0	0	0	01
1286	GRE00187	ACEITE VISTONY 10W-30 2 GL	UND	INVENTARIO GRECIA	1	0	0	01
1288	GRE00189	LUBRICANTE EN AEROSOL MULTIUSOS 372 ML- WD-40	UND	INVENTARIO GRECIA	1	0	0	01
1289	GRE00190	HOJA DE CIERRA	UND	INVENTARIO GRECIA	2	0	0	01
1290	GRE00191	MEDIDOR DE AGUA MARCA KEPLER	UND	INVENTARIO GRECIA	1	0	0	01
1291	GRE00192	RODILLOS DE 9"	UND	INVENTARIO GRECIA	2	0	0	01
1292	GRE00193	INTERUPTOR	UND	INVENTARIO GRECIA	1	0	0	01
855	MKT00031	DRON DJI AIR 2S (EQUIPO MÁS ESTUCHE+3BATERIAS+RADIOCONTROL DJI RS+ CABLE+ADAPTADOR DE CARGA+BASE DE CARGA)  (ACTIVO N° 000110)	UND	UTILES DE MARKETING	0	0	0	01
878	MKT00056	CABLE JACK PARA MICROFONO ALAMBRICO	UND	UTILES DE MARKETING	0	0	0	01
1013	OTR00007	JUEGO DE 6 TAZAS CRISTALINAS "RED CHERRY"	UND	OTROS	1	0	0	12
851	MKT00027	CARGADOR DE CÁMARA (COMPARTIDO PARA LAS 2 CÁMARAS)	UND	UTILES DE MARKETING	1	0	0	01
1014	OTR00008	BANDEJA SEMIRECTANGULAR DE MADERA "CASA IDEAS"	UND	OTROS	1	0	0	12
853	MKT00029	OBJETIVO SONY 16-50 MM E-MOUNT	UND	UTILES DE MARKETING	1	0	0	01
854	MKT00030	OBJETIVO SONY 55-210 MM E-MOUNT	UND	UTILES DE MARKETING	1	0	0	01
1015	OTR00009	JUEGO DE VASOS GRANDES X 50 U	UND	OTROS	3	0	0	12
856	MKT00034	DRON DJI AIR 2S (ACCESORIO TIPO ADAPTADOR)	UND	UTILES DE MARKETING	1	0	0	01
857	MKT00035	DRON DJI AIR 2S (REPUESTOS HELICES)	UND	UTILES DE MARKETING	6	0	0	01
858	MKT00036	VISOR 3D (DESTEK + CONTROL + ESTUCHE DESTEK)  (ACTIVO N° 000113)	UND	UTILES DE MARKETING	1	0	0	01
1016	OTR00010	SOPORTE DE REPISA METALICO NEGRO	UND	OTROS	6	0	0	12
860	MKT00038	SPEED LIGHT GODOX V1s + BATERÍA + CARGADOR + ESTUCHE + BASE ARAÑA+ ADAPTADOR PARA BATERÍA)  (ACTIVO N° 000829)	UND	UTILES DE MARKETING	1	0	0	01
1017	OTR00011	ALFOMBRAS DE DIFERENTES MEDIDAS	UND	OTROS	4	0	0	12
1018	OTR00012	JUEGO DE TAZAS DE VIDRIO X 6 U "RIPLEY HOME"	UND	OTROS	2	0	0	12
863	MKT00041	REFLECTOR NEEWER LED PHOTOGRAPHY LIGHT NL660 + ESTUCHE Y ADAPTADOR DE CORRIENTE  (ACTIVO N° 000824)	UND	UTILES DE MARKETING	4	0	0	01
864	MKT00042	PARANTE NEEWER PARA REFLECTOR  (ACTIVO N° 000824)	UND	UTILES DE MARKETING	4	0	0	01
865	MKT00043	PORTAFONDO GODOX 3X2M (2 PARANTES + 1 TRANSVERSAL + ESTUCHE)  (ACTIVO N° 000820)	UND	UTILES DE MARKETING	1	0	0	01
866	MKT00044	FONDO FOTOGRÁFICO VERDE CROMA 3X6M (ACTIVO N° 000825)	UND	UTILES DE MARKETING	1	0	0	01
867	MKT00045	FONDO FOTOGRÁFICO NEGRO CROMA 3X6M  (ACTIVO N° 000826)	UND	UTILES DE MARKETING	1	0	0	01
868	MKT00046	BATERÍA PARA REFLECTORES FB-NP-F970-B  (ACTIVO N° 000827)	UND	UTILES DE MARKETING	4	0	0	01
869	MKT00047	CARGADOR GENERICO PARA BATERIA DE REFLECTORES  (ACTIVO N° 000828)	UND	UTILES DE MARKETING	2	0	0	01
1019	OTR00013	SOGA BLANCA X 50 M	UND	OTROS	1	0	0	12
1293	GRE00194	TUBO PARA DOBLAR FIERRO 1/2	UND	INVENTARIO GRECIA	4	0	0	01
1294	GRE00195	TUBO PARA DOBLAR FIERRO 3/4	UND	INVENTARIO GRECIA	4	0	0	01
1295	GRE00196	ACEITE PARA MOTOR GASOLINA CHEVRON	UND	INVENTARIO GRECIA	1	0	0	01
849	MKT00025	CÁMARA SONY ALPHA A 7III (ACTIVO N° 000115)	UND	UTILES DE MARKETING	0	0	0	01
852	MKT00028	OBJETIVO SONY 28-70 MM E-MOUNT	UND	UTILES DE MARKETING	0	0	0	01
859	MKT00037	MICROFONOS DJI MIC KIT (2 MICROFONOS INALAMBRICOS + RECEPTOR + BASE DE CARGA + CARGADOR) (ACTIVO N° 000114)	UND	UTILES DE MARKETING	0	0	0	01
871	MKT00049	CARGADOR DE CECULAR IPHONE	UND	UTILES DE MARKETING	0	0	0	01
870	MKT00048	CELULAR IPHONE 16 128GB	UND	UTILES DE MARKETING	0	0	0	01
1296	GRE00197	DISCO DE MADERA DE 7"	UND	INVENTARIO GRECIA	1	0	0	01
1	UTE00001	PIZARRA DE CORCHO COLOR CAFÉ	UND	UTILES DE ESCRITORIO	1	0	0	01
2	PROD-002	Monitor LG 27"	UNIDAD	MERCADERIA	0	0	0	01
1297	GRE00198	DISCO DE MADERA DE 7 1/4"	UND	INVENTARIO GRECIA	1	0	0	01
1298	GRE00199	DISCO DE RARO	UND	INVENTARIO GRECIA	1	0	0	01
1012	OTR00006	BIDON DE H2O AZUL	UND	OTROS	3	0	0	12
1299	GRE00200	CILINDROS DE AGUA	UND	INVENTARIO GRECIA	3	0	0	01
995	UTE00076	PORTA CLIPS C IMAN NEGRO ARTESCO	UND	UTILES DE ESCRITORIO	4	3.5169	0	06
862	MKT00040	SUJETADOR DE CELULAR PARA TRIPODE  (ACTIVO N° 000823)	UND	UTILES DE MARKETING	0	0	0	01
861	MKT00039	TRIPODE K&F CONCEPT BH-28L + ESTUCHE DE TRANSPORTE   (ACTIVO N° 000819)	UND	UTILES DE MARKETING	0	0	0	01
1586	INF00073	MOUSE LOGITECH M170 INALAMBRICO (ACTIVO N° 0001157)	UND	INFORMÁTICA O IT	1	30.5085	0	21
1300	GRE00201	TUBO T DE FIERRO LARGO	UND	INVENTARIO GRECIA	1	0	0	01
1301	GRE00202	SUMIDEROS	UND	INVENTARIO GRECIA	2	0	0	01
1302	GRE00203	LLAVE 30" STANLEY	UND	INVENTARIO GRECIA	1	0	0	01
1304	GRE00205	TUERCA MARIPOSA METAL GRANDE D12	UND	INVENTARIO GRECIA	40	0	0	01
1305	GRE00206	LLAVE 13"/10" REGULABLE HEXAGONAL UYUSTOOLS	UND	INVENTARIO GRECIA	1	0	0	01
1306	GRE00207	BOTELLA FORMADOR DE BIOMASA	UND	INVENTARIO GRECIA	1	0	0	01
1307	GRE00208	VALVULA DE MEDICION DE AGUA	UND	INVENTARIO GRECIA	2	0	0	01
1308	GRE00209	PALO EXPANDIBLE PARA PINTAR	UND	INVENTARIO GRECIA	1	0	0	01
1309	GRE00210	PALO DE ESCOBA	UND	INVENTARIO GRECIA	2	0	0	01
1020	OTR00014	JUEGO DE LETRAS BLANCAS GRANDE "PDR"	UND	OTROS	1	0	0	12
999	UTE00081	CHINCHES SURTIDOS (CAX50) OVE	UND	UTILES DE ESCRITORIO	8	0.9161	0	06
1551	UTE00112	ARCHIVADORES BLANCOS A-4 PIONER LAYCONSA DE 250 PAGINAS	UNIDAD	UTILES DE ESCRITORIO	0	11.0169	0	22
1591	INF00078	MOUSE PAD TEROS CON SOPORTE DE MANO NEGRO 	UND	INFORMÁTICA O IT	3	12.7119	0	21
850	MKT00026	CÁMARA SONY ALPHA A 5100  (ACTIVO N° 000116)	UND	UTILES DE MARKETING	0	0	0	01
873	MKT00051	PARLANTE DECIBEL LS507 + PARANTE	UND	UTILES DE MARKETING	1	0	0	01
874	MKT00052	MOCHILA KYF CONCEPT PARA FOTOGRAFIA  (ACTIVO N° 000821)	UND	UTILES DE MARKETING	1	0	0	01
941	INF00001	AUDIFONOS HP MODELO H320GS (ACTIVO 000136) (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
876	MKT00054	CABLE C-C DEL MICROFONO ALAMBRICO BY-PM500	UND	UTILES DE MARKETING	1	0	0	01
879	MKT00057	CABLE JACK - XLR HEMBRA PARA MICROFONO	UND	UTILES DE MARKETING	1	0	0	01
942	INF00002	MODEM ARRIS TG3442 (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
987	INF00047	TINTA EPSON 544 NEGRO	UND	INFORMÁTICA O IT	0	27.9661	0	01
875	MKT00053	MICROFONO ALÁMBRICO COLOR NEGRO BY-PM500  (ACTIVO N° 000822)	UND	UTILES DE MARKETING	0	0	0	01
877	MKT00055	CABLE C-USB DEL MICROFONO ALAMBRICO BY-PM500	UND	UTILES DE MARKETING	0	0	0	01
1310	GRE00211	MINICOLCHON (AMARILLOS)	UND	INVENTARIO GRECIA	3	0	0	01
1311	GRE00212	TUBOS CODO QUE NO PASARON PRUEBA	UND	INVENTARIO GRECIA	6	0	0	01
1312	GRE00213	FILTRO DE MASCARILLA EN PQTE DE PAPEL	UND	INVENTARIO GRECIA	1	0	0	01
1313	GRE00214	PEGAMENTO AZUL PVC 1/4 NICOLL	UND	INVENTARIO GRECIA	2	0	0	01
1314	GRE00215	TERMINAL AISLADO T/PIN AMARILLO	UND	INVENTARIO GRECIA	7	0	0	01
1315	GRE00216	TERMINAL AISLADO T/ PIN AZUL	UND	INVENTARIO GRECIA	90	0	0	01
1047	MKT00058	COPA DORADA	UND	UTILES DE MARKETING	0	18.6441	0	11
1061	HER00018	GLOSS LOSARO TRANSPARENTE	UND	HERRAMIENTAS Y FERRETERÍA	0	63.5593	0	14
1054	HER00012	GALON DE THINER ACRÍLICO QUISOL	UND	HERRAMIENTAS Y FERRETERÍA	0	15.2542	0	14
1062	HER00019	THINNER ACRILICO ISSA 3LT	UND	HERRAMIENTAS Y FERRETERÍA	0	16.9492	0	14
872	MKT00050	PARLANTE JBL PARTY BOX STAGE 320 (PARCIALMENTE ABOLLADO) + CABLE 2 PINES  (ACTIVO N° 000812)	UND	UTILES DE MARKETING	0	0	0	01
848	OTR00004	RACK DE TV	UND	OTROS	2	0	0	12
969	INF00029	TINTA BROTHER BTD60BK NEGRO	UND	INFORMÁTICA O IT	2	16.94915	0	01
3	UTE00002	ARCHIVADOR VINIFAN PLASTIFICADO OFICIO L/ANCHO	UND	UTILES DE ESCRITORIO	20	0	0	01
1413	ELC00040	GUIRNALDA DE 10 METROS PARA FOCOS, 20 FOCOS POR GUIRNALDA (ACT 001133)	UND	ELECTRICIDAD E ILUMINACIÓN	1	0	0	17
986	INF00046	TINTA EPSON 544 CYAN	UND	INFORMÁTICA O IT	1	13.98305	0	01
966	INF00026	TINTA EPSON T01D1 NEGRO	UND	INFORMÁTICA O IT	0	0	0	01
970	INF00030	TINTA BROTHER BT50013PK TRICOLOR AMARILLO MAGENTA Y CYAN	UND	INFORMÁTICA O IT	0	37.28815	0	01
943	INF00003	PLACA MADRE GIGABYTE X570S AURUS ELITE AX CON PROCESADOR (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
944	INF00004	PROYECTOR WESTMINSTER VS313 (ACTIVO 000055) (CARGADOR +HDMI+CABLE DE PODER + CABLE DE VIDEO + CONTROL)	UND	INFORMÁTICA O IT	1	0	0	01
967	INF00027	AUDIFONOS LOGITECH H390	UND	INFORMÁTICA O IT	2	0	0	01
968	INF00028	TINTA HP GT53XL	UND	INFORMÁTICA O IT	1	0	0	01
982	INF00042	MOUSE LOGITECH M170 (ACTIVO N° 000173)	UND	INFORMÁTICA O IT	0	0	0	01
971	INF00031	LAPTOP LENOVO PF3K5MQ (ACTIVO N° 000012) (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
972	INF00032	BOMBA DE IMPRESORA BROTHER (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
973	INF00033	MOUSE LOGITECH M170 (INOPERATIVO)	UND	INFORMÁTICA O IT	4	0	0	01
974	INF00034	TECLADO LOGITECH K235	UND	INFORMÁTICA O IT	1	0	0	01
975	INF00035	JUEGO DE DESARMADORES X30 TRUPER (ACTIVO N° 000183)	UND	INFORMÁTICA O IT	1	0	0	01
977	INF00037	SOPLADORA DE AIRE AZUL PB006 220-420 V 50/60HZ 600 W SIN BOLSA (ACTIVO N° 000964)	UND	INFORMÁTICA O IT	1	0	0	01
1410	INF00053	TONER KYOCERA ORIGINAL TK-1175 BLACK	UND	INFORMÁTICA O IT	0	266.9492	0	21
979	INF00039	MOTO BUDS HWAKV2WS CON REPUESTOS (ACTIVO N° 000965)	UND	INFORMÁTICA O IT	1	0	0	01
980	INF00040	MICROFONO DE LA TABLET LENOVO (ACTIVO N° 000958)	UND	INFORMÁTICA O IT	1	0	0	01
981	INF00041	TECLADO LOGITECH K120	UND	INFORMÁTICA O IT	1	0	0	01
983	INF00043	LAPICERO DIGITAL DE TABLET LENOVO (ACTIVO N° 000958)	UND	INFORMÁTICA O IT	1	0	0	01
1424	UTE00090	PILAS RECARGABLES RADIOSHACK AA	UND	UTILES DE ESCRITORIO	4	14.8093	0	22
1418	UTE01013	PAPEL FOTOGRÁFICO "EINS" BRILLANTE A-4 GLOSSY 180 GR (PQT X 20 U)	PQT	UTILES DE ESCRITORIO	0	3.4746	0	22
1022	OTR00016	MESA PEQUEÑA DE VIDRIO PARA SALA	UND	OTROS	1	0	0	12
1531	PRO03001	CINTA LED COLOR CÁLIDO	UND	PROYECTOS	0	5.9322	0	19
1021	OTR00015	PARAGUAS ROSADO	UND	OTROS	1	0	0	12
1552	UTE00113	FILES COLOR NEGRO A-4 	UND	UTILES DE ESCRITORIO	19	0.5763	0	06
1459	INF00063	USB 2.0 CABLE MACHO - HEMBRA RADIOSHACK	UND	INFORMÁTICA O IT	1	0	0	21
1458	INF00062	TINTA HP GT52 YELLOW	UND	INFORMÁTICA O IT	1	0	0	21
1451	INF00055	TINTA CANON 16 CYAN	UND	INFORMÁTICA O IT	1	0	0	21
4	UTE00003	SOBRE GRAFIPAPEL MANILA A-4 (24X34 CM)	UND	UTILES DE ESCRITORIO	263	0	0	01
1433	UTE00094	CINTA MASKING TAPE SHURTAPE 1/2'' X 40 YD	UND	UTILES DE ESCRITORIO	1	0	0	22
1461	MKT00061	RULETA PEQUEÑA "PDR" CON BASE BLANCA E INDICADOR ROJO (ACTIVO N° 001136)	UND	UTILES DE MARKETING	1	0	0	11
1566	UTE00116	PAPEL MANTEQUILLA GRAPHOS 70X100 CM	UND	UTILES DE ESCRITORIO	0	0.678	0	06
1468	OTR00021	BROCHA PEQUEÑA C&A	UND	OTROS	1	0	0	12
1521	PRO00058	DECO BORDE CURVO 10MMX240CM	UND	PROYECTOS	0	16.8644	0	19
1519	PRO00056	FRAGUA PREM JADE 1KG	UND	PROYECTOS	0	10.0847	0	19
978	INF00038	CRIMPEADOR 3 EN 1 COLOR: AZUL  (ACTIVO N°000179)	UND	INFORMÁTICA O IT	0	0	0	01
976	INF00036	ALICATE DE PUNTA Y CORTE 2 EN 1 TRUPER (ACTIVO N° 000184)	UND	INFORMÁTICA O IT	0	0	0	01
1516	PRO00053	BAMBUCILLO DE 6 MT X 10 U	UND	PROYECTOS	0	30	0	19
1515	PRO00052	BAMBU DE 6 MT	UND	PROYECTOS	0	75	0	19
11	UTE00010	RESALTADOR FABER CASTELL 48 AMARILLO	UND	UTILES DE ESCRITORIO	5	1.6949	0	01
90	UTL00013	PAPEL HIGIENICO GRANDE SUPER	UND	UTILES DE LIMPIEZA	12	7.5115457	0	01
1339	GRE00240	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0175	UND	INVENTARIO GRECIA	1	0	0	01
732	UTL01001	MASCARILLAS TORI (50U X PQT)	PQT	UTILES DE LIMPIEZA	4	0	0	01
96	UTL00019	TRAPEADORES	UND	UTILES DE LIMPIEZA	7	0	0	01
18	UTE00017	PLUMON FABER CASTELL 123 P/PIZARRA JUMBO ROJO	UND	UTILES DE ESCRITORIO	3	2.03392	0	01
79	UTL00002	MATAMOSCAS SAPOLIO	UND	UTILES DE LIMPIEZA	0	0	0	01
1037	DEC00015	LAMPARA DE PIE TIPO TRIPODE ACTIVO N° 000475	UND	DECORACIÓN Y ACABADOS	1	0	0	01
12	UTE00011	RESALTADOR FABER CASTELL 48 CELESTE	UND	UTILES DE ESCRITORIO	0	0	0	01
1419	MKT00059	TROFEO DORADO	UND	UTILES DE MARKETING	0	25.4237	0	11
14	UTE00013	RESALTADOR FABER CASTELL 48 ROSADO	UND	UTILES DE ESCRITORIO	1	0	0	01
991	INF00051	CARTUCHO TINTA HP 712 NEGRO 80 ML	UND	INFORMÁTICA O IT	0	0	0	01
990	INF00050	CARTUCHO TINTA HP 712 AMARILLO 29ML	UND	INFORMÁTICA O IT	0	0	0	01
989	INF00049	CARTUCHO TINTA HP 712 MAGENTA 29ML	UND	INFORMÁTICA O IT	1	0	0	01
988	INF00048	CARTUCHO TINTA HP 712 CYAN 29ML	UND	INFORMÁTICA O IT	2	0	0	01
1004	UTE00084	SELLO 4911 AUTOMÁTICO 38X14MM TRODAT	UND	UTILES DE ESCRITORIO	0	22.0339	0	06
21	UTE00020	TAJADOR ARTESCO C/DEPOSITO METAL	UND	UTILES DE ESCRITORIO	21	0	0	01
1000	UTE01012	PAPEL FOTOCOPIA OXFORD 75GR A-4 PQTX500	PQT	UTILES DE ESCRITORIO	1	8.6864	0	06
880	ACT00001	MUEBLE COLOR MANZANO DE 2 PISOS DE MELAMINA CON 2 LLAVES (ACTIVO N° 000967)	UND	ACTIVOS	0	200	0	01
7	UTE00006	ENGRAMPADOR ARTESCO M-527 NEGRO (CAP. 25HJS)	UND	UTILES DE ESCRITORIO	3	0	0	01
81	UTL00004	CREMA PARA MUEBLES, CUERO Y MADERA REVIVE MR.CLEANER	UND	UTILES DE LIMPIEZA	5	0	0	01
1068	PAQ00012	BROCHA CA 1/2	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	1.6949	0	18
80	UTL00003	ESPONJA VIRUTEX	UND	UTILES DE LIMPIEZA	25	0	0	01
734	UTL01003	BOLSAS DE POLIETILENO CONDOR 140X7 (100 U X PQT) GRANDES	PQT	UTILES DE LIMPIEZA	3	0	0	01
82	UTL00005	LUSTRAMUEBLES PREMIO	UND	UTILES DE LIMPIEZA	4	0	0	01
1553	UTE00114	REGLA METÁLICA DE 30 CM	UND	UTILES DE ESCRITORIO	0	3.8136	0	22
1565	UTE00115	SEPARADOR DE 12 COLORES A4 ARTESCO	UND	UTILES DE ESCRITORIO	0	5.2542	0	06
19	UTE00018	PLUMON FABER CASTELL 123 P/PIZARRA JUMBO VERDE	UND	UTILES DE ESCRITORIO	4	2.03392	0	01
10	UTE00009	CORRECTOR VINIFAN T/LAPICERO (9ML)	UND	UTILES DE ESCRITORIO	2	0.9746	0	01
992	INF00052	CARGADOR SAMSUNG ADAPTER ATADS30JBS ENTRADA ANTIGUA MICROUSB	UND	INFORMÁTICA O IT	1	0	0	01
95	UTL00018	PAÑO MICROFIBRA 20*20	UND	UTILES DE LIMPIEZA	0	0	0	01
17	UTE00016	PLUMON FABER CASTELL 123 P/PIZARRA JUMBO NEGRO	UND	UTILES DE ESCRITORIO	3	2.03392	0	01
133	DEC00012	CORTINAS TIPO TELA	UND	DECORACIÓN Y ACABADOS	6	0	0	01
15	UTE00014	RESALTADOR FABER CASTELL 48 VERDE	UND	UTILES DE ESCRITORIO	4	1.6949	0	01
1592	INF00079	KIT DE LIMPIEZA PARA LAPTOP	UND	INFORMÁTICA O IT	1	8.4746	0	21
22	UTE00021	REGLA ARTESCO X30CM CRISTAL	UND	UTILES DE ESCRITORIO	11	0	0	01
88	UTL00011	LIMPIATODO DESINFECTANTE SAPOLIO 4.9 L.	UND	UTILES DE LIMPIEZA	2	0	0	01
89	UTL00012	ALCOHOL EN GEL ASEA-T 1 GALÓN	UND	UTILES DE LIMPIEZA	2	0	0	01
1038	DEC00016	LAMPARA DE PIE TIPO TRIPODE ACTIVO N° 000544	UND	DECORACIÓN Y ACABADOS	1	0	0	01
92	UTL00015	BALDE AMARILLO CON CERA	UND	UTILES DE LIMPIEZA	1	0	0	01
733	UTL01002	BOLSAS DE POLIETILENO CONDOR 20X30 (100 U X PQT) MEDIANAS	PQT	UTILES DE LIMPIEZA	1	0	0	01
86	UTL00009	PAPEL HIGIENICO CHICO IDEAL	UND	UTILES DE LIMPIEZA	1	0.98304	0	01
1064	HER00020	THINNER LOSARO X LITRO	UND	HERRAMIENTAS Y FERRETERÍA	0	10.1695	0	14
13	UTE00012	RESALTADOR FABER CASTELL 48 NARANJA	UND	UTILES DE ESCRITORIO	6	1.4527714	0	01
1070	ELC00039	TOMA SOBREPONER BTICINO	UND	ELECTRICIDAD E ILUMINACIÓN	0	18.6441	0	17
996	UTE00077	BANDERITA ARTESCO NEON SURTIDO X 8	UND	UTILES DE ESCRITORIO	58	2.7034	0	06
93	UTL02001	DETERGENTE MULTIUSOS SAPOLIO 13.5KG	KG.	UTILES DE LIMPIEZA	0	0	0	01
1035	DEC00013	CORTINA BLACK OUT TEXTURADA 140 X 220 CM	UND	DECORACIÓN Y ACABADOS	1	0	0	01
1036	DEC00014	VIDRIO TEMPLADO DE FORMA CUADRADA 40 X 40 CM	UND	DECORACIÓN Y ACABADOS	3	0	0	01
91	UTL00014	SHAMPOO PARA ALFOMBRAS, TAPICES Y CORTINAS PROLIMPIA	UND	UTILES DE LIMPIEZA	1	0	0	01
630	UTE00005	BANDERITA ARTESCO NEON PET X5 COLORES	UND	UTILES DE ESCRITORIO	0	0	0	01
84	UTL00007	GUANTE SPRO ANTIQUIMICOS	UND	UTILES DE LIMPIEZA	2	14.124267	0	01
97	UTL00020	ESPONJA PARA ENCERAR TEKMISUR	UND	UTILES DE LIMPIEZA	7	0	0	01
1051	PYS00016	VALVULA DE PASO DE 32	UND	PLOMERÍA Y SANITARIO	0	23.7288	0	15
1048	HER00009	TENASA PARA SOLDAR ECONOMICA	UND	HERRAMIENTAS Y FERRETERÍA	0	12.7119	0	14
1340	GRE00241	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0176	UND	INVENTARIO GRECIA	0	0	0	01
1056	HER00014	BARNIZ X 1/4 GL	UND	HERRAMIENTAS Y FERRETERÍA	0	14.4068	0	14
98	UTL00016	RECOGEDOR HUDE	UND	UTILES DE LIMPIEZA	0	0	0	01
94	UTL00017	BALDE DE 17 LITROS HUDE	UND	UTILES DE LIMPIEZA	1	0	0	01
1453	INF00057	TINTA CANON 16 MAGENTA	UND	INFORMÁTICA O IT	1	0	0	21
32	UTE00031	FINEPEN FABER CASTELL 499 AZUL	UND	UTILES DE ESCRITORIO	12	0	0	01
5	UTE00004	SOBRE GRAFIPAPEL MANILA 1/2 OFICIO (19X25.5 CM)	UND	UTILES DE ESCRITORIO	144	0	0	01
34	UTE00033	FINEPEN FABER CASTELL 499 ROJO	UND	UTILES DE ESCRITORIO	10	0	0	01
8	UTE00007	PERFORADOR ARTESCO M-73 NEGRO (CAP. 25HJS)	UND	UTILES DE ESCRITORIO	3	0	0	01
33	UTE00032	FINEPEN FABER CASTELL 499 NEGRO	UND	UTILES DE ESCRITORIO	10	0	0	01
1044	SEG00006	EXTINTORES	UND	SEGURIDAD INDUSTRIAL	4	0	0	16
950	INF00010	RADIO COMUNICADOR TXPRO TX-320 (ACTIVO N°G0208)+ BASE (ACTIVO N°G0207)	UND	INFORMÁTICA O IT	0	0	0	01
35	UTE00034	BOLIGRAFO FABER CASTELL 031 AZUL (0.8MM)	UND	UTILES DE ESCRITORIO	2	0	0	01
902	UTL00023	PULVERIZADOR REPUESTO	UND	UTILES DE LIMPIEZA	4	2.5424	0	01
1043	SEG00005	CASCOS DE SEGURIDAD	UND	SEGURIDAD INDUSTRIAL	7	0	0	16
903	UTL00024	LIMPIATODO DESINFECTANTE SAPOLIO 4.2 L.	UND	UTILES DE LIMPIEZA	2	15.2542	0	01
694	UTE00069	FORRO AUTOADHESIVO 3M X 0.45M ARTESCO "PAPEL CONTACT"	UND	UTILES DE ESCRITORIO	3	0	0	01
49	UTE00048	TIJERA ARTESCO OFICINA GRANDE 8¨	UND	UTILES DE ESCRITORIO	3	0	0	01
692	UTE00067	BINDER CLIPS ARTESCO 2¨ 51 MM (CJAX12)	UND	UTILES DE ESCRITORIO	60	0	0	01
36	UTE00035	BOLIGRAFO FABER CASTELL 031 NEGRO (0.8MM)	UND	UTILES DE ESCRITORIO	0	0	0	01
37	UTE00036	BOLIGRAFO FABER CASTELL 031 ROJO (0.8MM)	UND	UTILES DE ESCRITORIO	0	0	0	01
1341	GRE00242	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0177	UND	INVENTARIO GRECIA	1	0	0	01
62	UTE00061	ARCHIVADOR PEQUEÑO ARTESCO	UND	UTILES DE ESCRITORIO	0	0	0	01
63	UTE00062	CUTTER SHINEWAY	UND	UTILES DE ESCRITORIO	0	0	0	01
47	UTE00046	MOTA PARA PIZARRA	UND	UTILES DE ESCRITORIO	0	0	0	01
43	UTE00042	GRAPA ARTESCO 26/6 X5000 (2-30HJS)	UND	UTILES DE ESCRITORIO	13	0	0	01
695	UTE00070	CINTA REFLECTANTE	UND	UTILES DE ESCRITORIO	3	0	0	01
696	UTE00071	PELOTA DE VOLEY VINIBALL	UND	UTILES DE ESCRITORIO	1	0	0	01
699	UTE00074	BOLIGRAFO FABER CASTELL 034 ROJO (0.8MM)	UND	UTILES DE ESCRITORIO	2	0	0	01
706	UTE01007	SEPARADOR CARTULINA A-4 C/OREJA VERDE 25 U X PQT CHOPERS	PQT	UTILES DE ESCRITORIO	1	0	0	01
915	UTL02002	DETERGENTE DOFFI X 15 KG	KG.	UTILES DE LIMPIEZA	8	3.6723	0	01
701	UTE01002	CARTULINA HILO BLANCO A-4 (180GR) 25 U X PQT CHOPERS	PQT	UTILES DE ESCRITORIO	8	0	0	01
702	UTE01003	CARTULINA HILO CREMA A-4 (180GR) 25 U X PQT CHOPERS	PQT	UTILES DE ESCRITORIO	18	0	0	01
698	UTE00073	BOLIGRAFO FABER CASTELL 034 NEGRO (0.8MM)	UND	UTILES DE ESCRITORIO	0	0	0	01
1554	ACT00025	MICROFONO CON CABLE DE 5 METROS MARCA AJV MODELO AJ-BETA58A (ACTIVO N° 001145)	UND	ACTIVOS	1	42.3729	0	07
65	UTE00064	TABLERO DE OFICIO TWINS	UND	UTILES DE ESCRITORIO	1	0	0	01
945	INF00005	PROYECTOR MITSUBISHI WD385U-EST (ACTIVO 000054) (CON MOCHILA)	UND	INFORMÁTICA O IT	1	0	0	01
25	UTE00024	EMBALAJE PEGAFAN 2¨X110YDS 770 ROJO CRISTAL	UND	UTILES DE ESCRITORIO	20	0	0	01
946	INF00006	RELOJ BIOMETRICO ZKTECO MB10-VL(HDMI+CABLE DE PODER + CONTROL)	UND	INFORMÁTICA O IT	1	0	0	01
901	UTL00022	ESCOBA SUPER DALIA PVC MIX CLASICA VIRUTEX	UND	UTILES DE LIMPIEZA	0	11.3305	0	01
1420	PRO00040	BOLSA DE PEGAMENTO CHEMAYOLIC BLANCO FLEXIBLE DE 25KG	UND	PROYECTOS	0	36.8644	0	19
900	UTL00021	PAÑO MICROFIBRA 40*40	UND	UTILES DE LIMPIEZA	5	2.2881	0	01
947	INF00007	ESTABILIZADOR FORZA FVR-1002 (INOPERATIVOS)	UND	INFORMÁTICA O IT	3	0	0	01
690	UTE00065	FASTENER ARTESCO ECO 50 U X PQT, SALEN EN UNIDADES	UND	UTILES DE ESCRITORIO	75	0.036836	0	01
44	UTE00043	PISTOLA CHICA PARA SILICONA CRISVAL	UND	UTILES DE ESCRITORIO	10	0	0	01
693	UTE00068	PORTALAPICEROS TWINS REDONDO	UND	UTILES DE ESCRITORIO	1	0	0	01
904	UTL00025	LAVA VAJILLA LIQUIDA PROLIMPIA GALON	UND	UTILES DE LIMPIEZA	1	25.4237	0	01
42	UTE00041	SILICONA EN BARRA DELGADA	UND	UTILES DE ESCRITORIO	46	0	0	01
64	UTE00063	SEPARADOR DE 12 COLORES TWINS A-4	UND	UTILES DE ESCRITORIO	0	0	0	01
697	UTE00072	BOLIGRAFO FABER CASTELL 034 AZUL (0.8MM)	UND	UTILES DE ESCRITORIO	1	0	0	01
1414	ELC00041	FOCOS O BOMBILLOS LED 4W LUZ CALIDA	UND	ELECTRICIDAD E ILUMINACIÓN	40	0.003617195	0	17
1066	HER00021	BISAGRA 1.1/2 "HERMEX"	UND	HERRAMIENTAS Y FERRETERÍA	0	1.6949	0	14
700	UTE01001	FILE MANILA GRAFIPAPEL A-4(23.5X32CM) 25 U X PQT	PQT	UTILES DE ESCRITORIO	7	3.28816	0	01
948	INF00008	RADIO COMUNICADOR TXPRO TX-320 (ACTIVO N°G0212) + BASE (ACTIVO N°G0206)	UND	INFORMÁTICA O IT	1	0	0	01
691	UTE00066	BINDER CLIPS ARTESCO 1 5/8¨ 41 MM (CJAX12)	UND	UTILES DE ESCRITORIO	38	0	0	01
952	INF00012	RADIO COMUNICADOR TXPRO TX-320 (ACTIVO N°G0110)+ BASE (ACTIVO N°G0209)	UND	INFORMÁTICA O IT	0	0	0	01
907	UTL00029	HISOPO O CEPILLO DE INODORO C/ BASE DAYR	UND	UTILES DE LIMPIEZA	3	5.5085	0	01
949	INF00009	RADIO COMUNICADOR TXPRO TX-320 (ACTIVO N°G0214)+ BASE (ACTIVO N°G0211)	UND	INFORMÁTICA O IT	0	0	0	01
40	UTE00039	SILICONA LIQUIDA VINIFAN 250 ML	UND	UTILES DE ESCRITORIO	2	0	0	01
39	UTE00038	GOMA EN BARRA VINIFAN 40 GR	UND	UTILES DE ESCRITORIO	13	0	0	01
906	UTL00028	DESATORADOR DE JEBE DAYR	UND	UTILES DE LIMPIEZA	3	6.3559	0	01
951	INF00011	RADIO COMUNICADOR TXPRO TX-320 (ACTIVO N°G0109)+ BASE (ACTIVO N°G0213)	UND	INFORMÁTICA O IT	1	0	0	01
953	INF00013	RADIO COMUNICADOR TXPRO TX-320 (ACTIVO N°G0210)+ BASE (ACTIVO N°G0215)	UND	INFORMÁTICA O IT	1	0	0	01
905	UTL00027	CERA ROJA LIQUIDA AUTOBRILLANTE PROLIMPIA GALON	UND	UTILES DE LIMPIEZA	7	15.2542	0	01
1452	INF00056	TINTA CANON 16 BLACK	UND	INFORMÁTICA O IT	1	0	0	21
708	UTE01009	CHINCHES 10 MM 100 U X PQT ARTESCO	PQT	UTILES DE ESCRITORIO	1	0	0	01
756	MKT00021	MÓDULO DE BRIGHTON COMPLETO	UND	UTILES DE MARKETING	0	0	0	01
104	MKT00002	TABLAS DE QUESO	UND	UTILES DE MARKETING	68	0	0	01
758	MKT00023	ANFORA DE SORTEO BRIGHTON	UND	UTILES DE MARKETING	0	0	0	01
105	MKT00003	MÓDULO PALMA COMPLETO	UND	UTILES DE MARKETING	1	0	0	01
107	MKT00005	TOLDO 3X3 (ACTIVO N°000922)	UND	UTILES DE MARKETING	1	0	0	01
108	MKT00006	BACK IN PDR CON LUCES	UND	UTILES DE MARKETING	1	0	0	01
109	MKT00007	MÓDULO PDR GARITA	UND	UTILES DE MARKETING	1	0	0	01
110	MKT00008	ROLL SCREEN BRIGHTON	UND	UTILES DE MARKETING	3	0	0	01
111	MKT00009	ROLL SCREEN PDR	UND	UTILES DE MARKETING	5	0	0	01
112	MKT00010	ROLL SCREEN VACIO	UND	UTILES DE MARKETING	1	0	0	01
113	MKT00011	PORTAGLOBOS	UND	UTILES DE MARKETING	1	0	0	01
115	MKT00013	SEÑAL ÉTICA BRIGHTON	UND	UTILES DE MARKETING	1	0	0	01
116	MKT00014	SET DE BOLOS PARA NIÑOS	UND	UTILES DE MARKETING	1	0	0	01
117	MKT00015	SET DE LETRAS MORADAS PEQUEÑAS "INMOBILIARIA" COMPLETA	UND	UTILES DE MARKETING	1	0	0	01
118	MKT00016	SET DE FORMAS O FIGURAS MORADAS	UND	UTILES DE MARKETING	3	0	0	01
119	MKT00017	SET DE LETRAS MORADAS MEDIANAS	UND	UTILES DE MARKETING	2	0	0	01
120	MKT00018	SET DE LETRAS BLANCAS DE TAMAÑO VARIADO	UND	UTILES DE MARKETING	1	0	0	01
121	MKT00019	RECTÁNGULOS DE MADERA	UND	UTILES DE MARKETING	6	0	0	01
755	MKT00020	MÓDULO DE PALMA INCOMPLETO	UND	UTILES DE MARKETING	2	0	0	01
757	MKT00022	SET DE LETRAS MORADAS PEQUEÑAS "INMOBILIARIA" INCOMPLETA	UND	UTILES DE MARKETING	1	0	0	01
45	UTE00044	FUNDA PORTAPAPEL ARTESCO A-4 MICA DELGADA	UND	UTILES DE ESCRITORIO	34	0	0	06
759	MKT00024	MALETIN ESTILO INGLES	UND	UTILES DE MARKETING	1	0	0	01
106	MKT00004	MÓDULO BRIGHTON INCOMPLETO	UND	UTILES DE MARKETING	0	0	0	01
1342	GRE00243	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0178	UND	INVENTARIO GRECIA	1	0	0	01
134	ELC00001	CABLE NLT 2X16 AWG 2 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
135	ELC00002	CABLE NLT 2X16 AWG 2.2 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
136	ELC00003	CABLE NLT 2X16 AWG 3 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
137	ELC00004	CABLE NLT 2X16 AWG 3.3 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
138	ELC00005	CABLE NLT 2X16 AWG 4 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
78	UTL00001	LIMPIAVIDRIOS PROLIMPIA	UND	UTILES DE LIMPIEZA	1	5.50845	0	01
1317	GRE00218	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0152	UND	INVENTARIO GRECIA	1	0	0	01
1350	GRE00251	EXTENSION GRIS	UND	INVENTARIO GRECIA	0	0	0	01
6	UTE01005	SEPARADOR CARTULINA A-4 C/OREJA ROSADO 25 U X PQT CHOPERS	PQT	UTILES DE ESCRITORIO	2	0	0	01
103	MKT00001	PISCO QUEBRANTA	UND	UTILES DE MARKETING	48	0	0	01
707	UTE01008	PAPEL ADHESIVO TWINS A-4 MATE 100 U X PQT	PQT	UTILES DE ESCRITORIO	1	0	0	01
954	INF00014	RADIO COMUNICADOR ROADTRIP T667 (ACTIVO N°000735) (INOPERATIVOS)	UND	INFORMÁTICA O IT	2	0	0	01
955	INF00015	WIFI ROUTER TP-LINK ARCHER C6 (ACTIVO N° 000966) + CARGADOR	UND	INFORMÁTICA O IT	1	0	0	01
956	INF00016	WIFI ROUTER TP-LINK ARCHER C50 (ACTIVO N°000096)	UND	INFORMÁTICA O IT	1	0	0	01
957	INF00017	WIFI ROUTER TP-LINK ARCHER C50 (ACTIVO N°000097)	UND	INFORMÁTICA O IT	1	0	0	01
958	INF00018	WIFI ROUTER TP-LINK ARCHER C24 (ACTIVO N°000098)+CARGADOR	UND	INFORMÁTICA O IT	1	0	0	01
959	INF00019	WIFI ROUTER TENDA AC10U (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
960	INF00020	LAPTOP ASUS FX506L (ACTIVO N° 000007) (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
961	INF00021	LAPTOP CHUWI HEROBOOK PRO+ (INOPERATIVO)	UND	INFORMÁTICA O IT	1	0	0	01
963	INF00023	CARGADOR DE LAPTOP ASUS FX506L	UND	INFORMÁTICA O IT	1	0	0	01
114	MKT00012	CABALLETE O ATRIL DE 1.70M	UND	UTILES DE MARKETING	1	0	0	01
122	DEC00001	FAROLES DECORATIVOS CON LAMPARA	UND	DECORACIÓN Y ACABADOS	8	0	0	01
123	DEC00002	LAMPARA DECORATIVA 10W LED FILAMENTO (LUZ AMARILLA)	UND	DECORACIÓN Y ACABADOS	4	0	0	01
124	DEC00003	LAMPARA DECORATIVA DE FORMA TRIANGULO AMAZON	UND	DECORACIÓN Y ACABADOS	4	0	0	01
125	DEC00004	LÁMPARA DECORATIVA DE TECHO L25648-18-03	UND	DECORACIÓN Y ACABADOS	2	0	0	01
126	DEC00005	LAMPARA DECORATIVA TIPO PLAFON	UND	DECORACIÓN Y ACABADOS	4	0	0	01
127	DEC00006	LAMPARA G125 LED DE FILAMENTO (LUZ AMARILLA) DECORATIVO 7W LIGHTECH	UND	DECORACIÓN Y ACABADOS	1	0	0	01
128	DEC00007	LAMPARA G125 LED DE FILAMENTO (LUZ AMARILLA) OPALUX 8W LIGHTECH	UND	DECORACIÓN Y ACABADOS	2	0	0	01
129	DEC00008	COVER STAND DECORATION NEGRO	UND	DECORACIÓN Y ACABADOS	1	0	0	01
130	DEC00009	RIEL PARA CORTINAS 1.5M	UND	DECORACIÓN Y ACABADOS	3	0	0	01
131	DEC00010	RIEL PARA CORTINAS 1.2M	UND	DECORACIÓN Y ACABADOS	4	0	0	01
132	DEC00011	CORTINAS ROLLER	UND	DECORACIÓN Y ACABADOS	3	0	0	01
1053	PYS00018	ABRAZADERAS DE 1/2	UND	PLOMERÍA Y SANITARIO	0	1.6949	0	15
962	INF00022	TINTA EPSON 504 NEGRO EPSON	UND	INFORMÁTICA O IT	0	0	0	01
1439	UTE00100	FRASCO DE PINTURA LIZ BRILLO VERDE CLARO 50ML	UND	UTILES DE ESCRITORIO	1	0	0	22
1443	UTE00104	FRANCO DE TINTA PARA TECIDO ACRILEX CELESTE 37 ML	UND	UTILES DE ESCRITORIO	1	0	0	22
77	UTE01011	HOJA BOND A-4 MILLENIUM PAQUETES 500 U X PQT	PQT	UTILES DE ESCRITORIO	0	0	0	06
139	ELC00006	CABLE NLT 2X16 AWG 7 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
140	ELC00007	CABLE NLT 2X18 AWG 2 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
141	ELC00008	CABLE NLT 2X18 AWG 2.5 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
142	ELC00009	CABLE NLT 2X18 AWG 3 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
143	ELC00010	CABLE NLT 2X18 AWG 3 M. CON EMPALME	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
144	ELC00011	CABLE NLT 2X18 AWG 6 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
145	ELC00012	CABLE NLT 2X18 AWG 7.5 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
146	ELC00013	CABLE NLT 2X18 AWG 8.5 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
147	ELC00014	CABLE NLT 3X16 AWG 4 M. CON EMPALME	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
148	ELC00015	CABLE NLT 3X16 AWG 6 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
149	ELC00016	DICROICO CON ACCESORIO 6W	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
150	ELC00017	DICROICOS LED I31110 PHELIX 7W	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
151	ELC00018	REFLECTOR DE 30W (OPALUX)	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
152	ELC00019	REFLECTORES OPALUX 10W	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
153	ELC00020	TIRA LED AMARILLA POR PEDAZOS	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
154	ELC00021	INTERRUPTOR TERMOMAGNÉTICO TIVEN 2X100 A	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
155	ELC00022	INTERRUPTOR TERMOMAGNÉTICO TIVEN 2X40 A	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
156	ELC00023	INTERRUPTOR TERMOMAGNÉTICO BTEDIN 2X60 A BTICINO	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
157	ELC00024	INTERRUPTOR TERMOMAGNÉTICO BTEDIN 2X63 A BTICINO	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
158	ELC00025	INTERRUPTOR TERMOMAGNÉTICO BTEDIN 2X40 A SCHNEIDER	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
159	ELC00026	INTERRUPTOR TERMOMAGNÉTICO BTEDIN 2X32 A BTICINO	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
160	ELC00027	INTERRUPTOR TERMOMAGNÉTICO BTEDIN 2X30 A BTICINO	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
161	ELC00028	INTERRUPTOR TERMOMAGNÉTICO BTEDIN 2X25 A BTICINO	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
162	ELC00029	INTERRUPTOR TERMOMAGNÉTICO BTEDIN 2X20 A SCHNEIDER	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
163	ELC00030	TABLERO DE 2 POLOS PVC PARA ADOSAR	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
164	ELC00031	INTERRUPTOR DIFERENCIAL BTEDIN 2X25 A SCHNEIDER	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
165	ELC00032	CAJA DE PASO 150X150X80(8X6X3)"	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
166	ELC00033	CAJA DE PASO 100X100X70	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
167	ELC00034	INTERRUPTOR DIFERENCIAL BTEDIN 2X16 A SCHNEIDER	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
168	ELC00035	TOMACORRIENTES PARA EMPOTRAR DOBLE CON PUESTA A TIERRA	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
169	ELC00036	CABLE UNIPOLAR NUMERO 12AWG ENTHW AL 90% DE 5 M.	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
170	ELC00037	TUBO CORRUGADO	UND	ELECTRICIDAD E ILUMINACIÓN	0	0	0	01
171	HER00001	NIVEL DE MANO TRUPER 24" (ANARANJADO CON PLOMO)	UND	HERRAMIENTAS Y FERRETERÍA	0	0	0	01
172	HER00002	NIVEL HECHIZO	UND	HERRAMIENTAS Y FERRETERÍA	0	0	0	01
173	HER00003	SOLDADERA ELECTRODO CELLOCORD AP (AW8 E6011)	UND	HERRAMIENTAS Y FERRETERÍA	0	0	0	01
174	HER00004	PLASTICO GRUESO TIPO ASTILLERA 6 M.	UND	HERRAMIENTAS Y FERRETERÍA	0	0	0	01
175	HER00005	VARILLA TERMINACION REDONDA 40 CM	UND	HERRAMIENTAS Y FERRETERÍA	0	0	0	01
176	HER00006	VARILLA TERMINACION EN GANCHO 40 CM	UND	HERRAMIENTAS Y FERRETERÍA	0	0	0	01
177	HER00007	BOLSA DE CLIPS DE FIJACIÓN	UND	HERRAMIENTAS Y FERRETERÍA	0	0	0	01
178	PAQ00001	SILICONA LIQUID NAILS ADHESIVE VIDARFLEX	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
29	UTE00028	MASKING 3M 48MMX50MM, (SIMILAR A PEGAFAN 2"X 40)	UND	UTILES DE ESCRITORIO	2	0	0	01
30	UTE00029	MASKING PEGAFAN 1¨X40	UND	UTILES DE ESCRITORIO	14	0	0	01
31	UTE00030	CINTA ADH PEGAFAN DOBLE FAZ 3/4"X11YDS	UND	UTILES DE ESCRITORIO	10	0	0	01
964	INF00024	CARGADOR DE LAPTOP LENOVO PF3K5MQ	UND	INFORMÁTICA O IT	1	0	0	01
965	INF00025	TINTA EPSON 504 AMARILLO EPSON	UND	INFORMÁTICA O IT	1	0	0	01
1556	PRO00071	KIT DE INSTALACIÓN DE LAVATORIO DE PVC METUSA	UND	PROYECTOS	0	29.661	0	19
27	UTE00026	CINTA ADH PEGAFAN 3/4¨X36YDS CRISTAL	UND	UTILES DE ESCRITORIO	14	0	0	01
179	PAQ00002	SILICONA SIKASIL IA	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
180	PAQ00003	BOLSA DE MASILLA PARA PARED	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
181	PAQ00004	ANTICORROSIVO CORROSTOP 3.785 L	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
182	PAQ00005	RECUBRIMIENTO ASFALTICO CHEMA	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
183	PAQ00006	MASILLA BONFLEX 530 GR.	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
184	PAQ00007	GRASA A-1	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
185	PAQ00008	SELLADOR MAS PINTURA MATE AMERICAN COLORS	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
1045	UTL00030	LEJÍA SAPOLIO X 5.0 KG	UND	UTILES DE LIMPIEZA	3	0	0	13
1001	UTE00082	BOLIGRAFO PILOT BP-1RT-7 AZUL	UND	UTILES DE ESCRITORIO	20	0.8651	0	06
1049	HER00010	CINTA TEFLON 3/4	UND	HERRAMIENTAS Y FERRETERÍA	0	1.2712	0	14
1318	GRE00219	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0153	UND	INVENTARIO GRECIA	1	0	0	01
28	UTE00027	MASKING PEGAFAN 2¨X40	UND	UTILES DE ESCRITORIO	5	0	0	01
1057	HER00015	PEGAMENTO INTERIOR CELIMA	UND	HERRAMIENTAS Y FERRETERÍA	0	16.5254	0	14
997	UTE00078	MOTA PIZARRA ARTESCO	UND	UTILES DE ESCRITORIO	2	2.2203	0	06
1005	MKT00032	CAJAS PARA 2 VASOS CON TAPA DURA Y MICA TRANSPARENTE DE LOGO "PALMA DEL RIO"	UND	UTILES DE MARKETING	53	18.7288	0	11
186	PAQ00009	RESINA PARA RECUBRIMIENTO EPOXIPLUS	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
187	PAQ00010	PINTURA EN AEROSOL ABRO	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	0	0	01
189	PYS00002	ADAPTADOR PARA MANGUERA DE 1 1/2"	UND	PLOMERÍA Y SANITARIO	0	0	0	01
190	PYS00003	CODO DE 1/2" 45° EN HIDRO	UND	PLOMERÍA Y SANITARIO	0	0	0	01
191	PYS00004	CODO DE 2" 90° DESAGUE	UND	PLOMERÍA Y SANITARIO	0	0	0	01
192	PYS00005	LLAVE UNIVERSAL PVC HIDRO 1 1/2"	UND	PLOMERÍA Y SANITARIO	0	0	0	01
193	PYS00006	NIPLE DE 6CM 1/2" COBRE	UND	PLOMERÍA Y SANITARIO	0	0	0	01
194	PYS00007	PN16 TEE PIPE FITTINY	UND	PLOMERÍA Y SANITARIO	0	0	0	01
195	PYS00008	TAPA CIEGA DE DESAGUE 6" METAL	UND	PLOMERÍA Y SANITARIO	0	0	0	01
197	PYS00010	TUBO DE ABASTO 1/2" X 1/2"	UND	PLOMERÍA Y SANITARIO	0	0	0	01
198	PYS00011	UNIÓN CON ROSCA DE 1/2" X 1/2" EN HIDRO	UND	PLOMERÍA Y SANITARIO	0	0	0	01
200	PYS00013	UNIÓN DE 1/2" A 3/4" EN HIDRO	UND	PLOMERÍA Y SANITARIO	0	0	0	01
201	PYS00014	UNIÓN UNIVERSAL 1/2" EN HIDRO	UND	PLOMERÍA Y SANITARIO	0	0	0	01
202	PYS00015	VÁLVULA DE 1/2" PVC	UND	PLOMERÍA Y SANITARIO	0	0	0	01
188	PYS00001	ACCESORIO DE INODORO TANQUE BAJO INCOMPLETO	UND	PLOMERÍA Y SANITARIO	0	0	0	01
196	PYS00009	TAPON MACHO 1/2" EN HIDRO RECICLADO	UND	PLOMERÍA Y SANITARIO	0	0	0	01
199	PYS00012	UNIÓN CON ROSCA DE 3/4" X 3/4" EN HIDRO RECICLADO	UND	PLOMERÍA Y SANITARIO	0	0	0	01
48	UTE00047	CUADERNO LORO A-4 CUADRICULADO X80HJS	UND	UTILES DE ESCRITORIO	7	0	0	01
52	UTE00051	TINTA PARA TAMPON NEGRO ARTESCO	UND	UTILES DE ESCRITORIO	2	0	0	01
56	UTE00055	PILA AAA TERAWARE	UND	UTILES DE ESCRITORIO	10	0	0	01
57	UTE00056	BOMBA DE AIREO INFLADOR BALLPUMP	UND	UTILES DE ESCRITORIO	1	0	0	01
58	UTE00057	PLASTICO FILM 50CM. TRANSPARENTE	UND	UTILES DE ESCRITORIO	0	0	0	01
55	UTE00054	PILA AA TERAWARE	UND	UTILES DE ESCRITORIO	0	0	0	01
1063	ELC00038	CABLE INDECO #12 X M 	UND	ELECTRICIDAD E ILUMINACIÓN	0	2.3729	0	17
1002	UTE00083	BOLIGRAFO FABER CASTELL 035-F TRILUX AZUL	UND	UTILES DE ESCRITORIO	32	0.3027	0	06
998	UTE00079	TINTA P/PRINTY O SELLO TRODAT 7011 NEGRO	UND	UTILES DE ESCRITORIO	2	7.0593	0	06
53	UTE00052	TINTA PARA TAMPON ROJO ARTESCO	UND	UTILES DE ESCRITORIO	3	0.9322	0	01
54	UTE00053	TINTA PARA TAMPON AZUL ARTESCO	UND	UTILES DE ESCRITORIO	3	0.9322	0	01
1069	HER00022	DESTORNILLADOR	UND	HERRAMIENTAS Y FERRETERÍA	0	5.9322	0	14
1577	UTE01014	PAPEL FOTOGRAFICO CBIT A-4 GLOSSY BRILLANTE 115 GR PQT X 100 U	PQT	UTILES DE ESCRITORIO	0	13.9831	0	22
1074	PRO00004	LIJAR PARA MADERA	UND	PROYECTOS	0	1.2712	0	19
59	UTE00058	CUADERNO DE CARGO GRAFIRESA	UND	UTILES DE ESCRITORIO	5	3.3051	0	01
709	UTE01010	ARTESCO CLIPS METALICOS 33 MM – CAJA X 100 UNID.	PQT	UTILES DE ESCRITORIO	3	0.8475	0	01
203	SEG00001	MASCARILLA CON FILTRO (804 ACTIVO) M7502	UND	SEGURIDAD INDUSTRIAL	1	0	0	16
205	SEG00003	CAPUCHÓN DE SEGURIDAD PARA VARILLAS 1/4"-3/8" 1/2" - 5/8"	UND	SEGURIDAD INDUSTRIAL	16	0	0	16
61	UTE00060	MICAS  GRUESAS VINIFAN A-4	UND	UTILES DE ESCRITORIO	203	0	0	01
204	SEG00002	ARNÉS AMARILLO	UND	SEGURIDAD INDUSTRIAL	1	0	0	16
60	UTE00059	SUPERGLUE CHEMMER	UND	UTILES DE ESCRITORIO	0	0	0	01
208	OTR00002	ACCESORIO DE CAMIONETA	UND	OTROS	2	0	0	12
1046	HER00008	MASILLA MADERA MARTELL	UND	HERRAMIENTAS Y FERRETERÍA	0	3.3898	0	14
1065	ACT00002	SILLA ATLANTIS ECO GIRATORIA (000962)	UND	ACTIVOS	0	127.1186	0	07
1050	HER00011	DESARMADOR	UND	HERRAMIENTAS Y FERRETERÍA	0	4.2373	0	14
1055	HER00013	THINER X 1 LITRO	UND	HERRAMIENTAS Y FERRETERÍA	0	7.6271	0	14
46	UTE00045	CUADERNO ANILLADO A-5X160 HJS MARKBOOK	UND	UTILES DE ESCRITORIO	2	0	0	01
1557	PRO00072	ACOPLE BUSHING DE BRONCE CROMADO DE 1/2" (L=1/2")	UND	PROYECTOS	0	4.2373	0	19
41	UTE00040	BANDEJA MALLA X3 PISOS NEGRO	UND	UTILES DE ESCRITORIO	0	0	0	01
50	UTE00049	POST IT ARTESCO 654 CUBO NEON 20300 3X3 5COL.	UND	UTILES DE ESCRITORIO	92	0	0	01
9	UTE00008	CORRECTOR FABER CASTELL T/CINTA 4MMX10M	UND	UTILES DE ESCRITORIO	3	0	0	01
51	UTE00050	POST IT ARTESCO MINI CUBO NEON 2X2 5COL. (250)	UND	UTILES DE ESCRITORIO	104	0	0	01
994	UTE00075	PAPELERA MALLA CIRCULAR MEDIANO NEGRO (28X26 CM)	UND	UTILES DE ESCRITORIO	0	7.9661	0	06
1351	GRE00252	BALDES DE 20 L	UND	INVENTARIO GRECIA	14	0	0	01
1067	PAQ00011	EKOTINTE CAOBA	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	15.2542	0	18
1058	HER00016	BROCHA DE 3"	UND	HERRAMIENTAS Y FERRETERÍA	0	5.0847	0	14
207	OTR00001	SOPORTE DE TV 85"	UND	OTROS	2	0	0	12
1060	SEG00007	FILTRO DE MASCARILLA	UND	SEGURIDAD INDUSTRIAL	0	5.0847	0	16
1352	GRE01001	MASCARILLA QUIRURGICO (PQT X 50 U)	PQT	INVENTARIO GRECIA	4	0	0	01
1353	GRE01002	CLAVO DE  CEMENTO DE (2 1/2) 3.5 X 65 MM (EN CAJA)	PQT	INVENTARIO GRECIA	1	0	0	01
1354	GRE01003	GUANTES QUIRURGICOS	PQT	INVENTARIO GRECIA	1	0	0	01
1355	GRE01004	REPUESTOS PARA CUTTER	PQT	INVENTARIO GRECIA	1	0	0	01
1356	GRE02001	MASILLA GRIS	KG.	INVENTARIO GRECIA	0.5	0	0	01
1357	GRE02002	TRAPO INDUSTRIALIZADO	KG.	INVENTARIO GRECIA	2	0	0	01
206	SEG00004	CAPUCHÓN DE SEGURIDAD PARA VARILLAS 3/4"-7/8" 1" - 1 1/4"	UND	SEGURIDAD INDUSTRIAL	1	0	0	16
1594	PRO00081	M^2 DE PISO 60X60 GRES PORC. SIENA BEIGE EXT. 1.44 - CELIMA	UND	PROYECTOS	40.32	31.3559	0	19
1072	PRO00002	BROCHA 4"	UND	PROYECTOS	0	6.7797	0	19
209	OTR00003	SOPORTE DE MONITOR DE TAMAÑOS DIFERENTES	UND	OTROS	5	0	0	12
1006	MKT00033	VASOS WISKEROS 0.22*0.18 M CON LOGO "PALMA DEL RIO"	UND	UTILES DE MARKETING	104	9.3644	0	11
1558	PRO00073	SILICONA DE PEGADO RÁPIDO SOUDAL FIX ALL TURBO X 195 GR	UND	PROYECTOS	0	24.4915	0	19
703	UTE01004	SEPARADOR CARTULINA A-4 C/OREJA AMARILLO 25 U X PQT CHOPERS	PQT	UTILES DE ESCRITORIO	3	3.3051	0	01
16	UTE00015	PLUMON FABER CASTELL 123 P/PIZARRA JUMBO AZUL	UND	UTILES DE ESCRITORIO	1	2.03392	0	01
83	UTL00006	GUANTE PROFESIONAL VIRUTEX	UND	UTILES DE LIMPIEZA	4	0	0	01
1579	UTE00118	BOLIGRAFO FABER CASTELL 032-F TRILUX ROJO	UND	UTILES DE ESCRITORIO	8	0.4237	0	22
1578	UTE00117	BOLIGRAFO FABER CASTELL 035-F TRILUX NEGRO	UND	UTILES DE ESCRITORIO	43	0.3153	0	22
1082	PRO00012	DIAMANTE PARA CORTADORA RUBI N°6	UND	PROYECTOS	0	63.5593	0	19
1358	GRE02003	CLAVO DE CALAMINA 2"	KG.	INVENTARIO GRECIA	12	0	0	01
1454	INF00058	TINTA CANON 16 AMARILLA	UND	INFORMÁTICA O IT	1	0	0	21
1430	UTE00091	ORGANIZADOR DE ESCRITORIO DE MALLA NEGRA PARA LIBROS DE 4 PISOS	UND	UTILES DE ESCRITORIO	1	0	0	22
1425	ACT00003	CORTADORA DE CERÁMICA DE 1.20 METROS MARCA INC-CO (ACT N° 001135)	UND	ACTIVOS	0	279.661	0	07
1359	GRE03001	CABLE VULCANIZADA GRIS 2X10 50MT/INDECO	MTR	INVENTARIO GRECIA	0	0	0	01
1421	PYS00019	FLAPPER DE INODORO MARCA SANI	UND	PLOMERÍA Y SANITARIO	0	5.5085	0	15
1096	PRO04003	THINNER ACRILICO	GAL	PROYECTOS	0	14.406775	0	19
1095	PRO04002	ANTICORROSIVO FRANJA	GAL	PROYECTOS	0	29.378	0	19
1094	PRO04001	AMERICAN COLORS GALON TURQUESA	GAL	PROYECTOS	0	88.1356	0	19
1093	PRO02005	LACA SELLADORA PARACAS	KG.	PROYECTOS	0	27.1186	0	19
1091	PRO02003	TRAPO INDUSTRIAL X KG	KG.	PROYECTOS	0	6.7797	0	19
1092	PRO02004	MASILLA PARA MADERA LOSARO X KG	KG.	PROYECTOS	0	3.3898	0	19
1090	PRO02002	TEMPLE NORWAY X KG	KG.	PROYECTOS	0	1.6949	0	19
1100	GRE00001	PANTALONES EPP DRILL ROJO	UND	INVENTARIO GRECIA	29	0	0	01
1130	GRE00031	RASTRILLO METAL	UND	INVENTARIO GRECIA	1	0	0	01
1131	GRE00032	RASTRILLO MADERA "TRUPER" (PDR 000784)	UND	INVENTARIO GRECIA	1	0	0	01
1132	GRE00033	RASTRILLO MADERA "TRUPER" (GRE G0031)	UND	INVENTARIO GRECIA	1	0	0	01
1133	GRE00034	PICO 5 "TRUPER" (PDR 000777)	UND	INVENTARIO GRECIA	1	0	0	01
1134	GRE00035	PICO 6 "TRUPER" (PDR 000778)	UND	INVENTARIO GRECIA	1	0	0	01
1135	GRE00036	PICO 2 MADERA (PDR 000780)	UND	INVENTARIO GRECIA	1	0	0	01
1136	GRE00037	PICO 1 MADERA (PDR 000781)	UND	INVENTARIO GRECIA	1	0	0	01
1137	GRE00038	PICO 3 MADERA (GRE G0029)	UND	INVENTARIO GRECIA	1	0	0	01
1138	GRE00039	PICO 4 MADERA (GRE G0030)	UND	INVENTARIO GRECIA	1	0	0	01
1139	GRE00040	LAMPA O PALA 1 "TRAMONTINA" (G0026)	UND	INVENTARIO GRECIA	1	0	0	01
1140	GRE00041	LAMPA O PALA 2 "TRAMONTINA" (G0027) MALOGRADO	UND	INVENTARIO GRECIA	1	0	0	01
1141	GRE00042	LAMPA O PALA 7 "TRAMONTINA"  (PDR 000771)	UND	INVENTARIO GRECIA	1	0	0	01
1142	GRE00043	LAMPA O PALA 3 "TRUPER" (PDR 000773) MALOGRADO	UND	INVENTARIO GRECIA	1	0	0	01
1143	GRE00044	LAMPA O PALA 4 "TRUPER" (PDR 000774)	UND	INVENTARIO GRECIA	1	0	0	01
1144	GRE00045	LAMPA O PALA 5 "TRUPER" (PDR 000775)	UND	INVENTARIO GRECIA	1	0	0	01
1145	GRE00046	LAMPA O PALA 6 "TRAMONTINA"  (G0028)	UND	INVENTARIO GRECIA	1	0	0	01
1146	GRE00047	LAMPA O PALA 8 "TRAMONTINA"  (G0129)	UND	INVENTARIO GRECIA	1	0	0	01
1147	GRE00048	LAMPA O PALA 9 MADERA	UND	INVENTARIO GRECIA	1	0	0	01
1148	GRE00049	LAMPA O PALA 10 MADERA	UND	INVENTARIO GRECIA	1	0	0	01
1149	GRE00050	LAMPA O PALA 11 MADERA	UND	INVENTARIO GRECIA	1	0	0	01
1150	GRE00051	LAMPA O PALA 12 MADERA	UND	INVENTARIO GRECIA	1	0	0	01
1151	GRE00052	BARRETA HEXAGONAL "HECHIZO" (G0032)	UND	INVENTARIO GRECIA	1	0	0	01
1152	GRE00053	BARRETA HEXAGONAL "HECHIZO" (G0033)	UND	INVENTARIO GRECIA	1	0	0	01
1153	GRE00054	BARRETA HEXAGONAL (G0147)	UND	INVENTARIO GRECIA	1	0	0	01
1089	PRO02001	YESO CERAMICO LOSARO X KG	KG.	PROYECTOS	0	3.3898	0	19
1088	PRO00018	PUNTAS TIPO PUNTA PARA ROTOMARTILLO ROJO	UND	PROYECTOS	0	12.7119	0	19
1087	PRO00017	PUNTAS TIPO CINCEL PARA ROTOMARTILLO ROJO	UND	PROYECTOS	0	12.7119	0	19
1086	PRO00016	RECOGEDOR METALICO	UND	PROYECTOS	0	8.4746	0	19
1085	PRO00015	ESCOPAS DE PVC	UND	PROYECTOS	0	12.7119	0	19
705	UTE01006	SEPARADOR CARTULINA A-4 C/OREJA CELESTE 25 U X PQT CHOPERS	PQT	UTILES DE ESCRITORIO	6	3.3051	0	01
1099	PRO05001	REMOVEDOR DE OXIDO ANYPSAY X LT	LT.	PROYECTOS	0	25.4237	0	19
1098	PRO04005	AMERICAN COLORS GALON BLANCO	GAL	PROYECTOS	0	88.1356	0	19
1097	PRO04004	BARNIZ FRANJA	GAL	PROYECTOS	0	38.1356	0	19
1084	PRO00014	ESPONJA TIPO LADRILLO	UND	PROYECTOS	0	1.6949	0	19
1415	INF00054	CONECTOR DE CABLE DE RED RJ45	UND	INFORMÁTICA O IT	0	0.8475	0	21
1434	UTE00095	ENGRAMPADOR FABER CASTELL E-25 NEGRO	UND	UTILES DE ESCRITORIO	2	0	0	22
1440	UTE00101	FRASCO DE PINTURA LIZ BRILLO AMARILLO 50 ML	UND	UTILES DE ESCRITORIO	1	0	0	22
1444	UTE00105	PINCEL CBIT  "ART COLLECTION"	UND	UTILES DE ESCRITORIO	2	0	0	22
1083	PRO00013	BOLSA DE NIVELADORES DE CERAMICA X 50 U	UND	PROYECTOS	0	14.4068	0	19
1445	UTE00106	ENGRAMPADOR ARTESCO M-727 NEGRO (CAP. 25HJS)	UND	UTILES DE ESCRITORIO	1	0	0	22
1446	UTE00107	TIJERA VINIFAN NARANJA CHICA	UND	UTILES DE ESCRITORIO	1	0	0	22
1447	UTE00108	CORRECTOR ARTESCO  9 ML	UND	UTILES DE ESCRITORIO	1	0	0	22
1059	HER00017	LIJAR DE METAL 80	UND	HERRAMIENTAS Y FERRETERÍA	0	2.1186	0	14
85	UTL00008	AROMATIZANTE EN AEROSOL GLADE	UND	UTILES DE LIMPIEZA	9	3.3246462	0	01
1052	PYS00017	UNION DE 32 MM	UND	PLOMERÍA Y SANITARIO	0	7.2034	0	15
1206	GRE00107	GRUPO ELECTROGENO  CATINI ACTIVO N° G0169	UND	INVENTARIO GRECIA	0	0	0	01
1462	MKT00062	TOLDO PALMA DEL RIO (ACTIVO N° 001137)	UND	UTILES DE MARKETING	1	0	0	11
1426	UTE00110	SELLO SHINY S-828 AUTOMÁTICO 56MMX33MM	UND	UTILES DE ESCRITORIO	0	42.3729	0	22
1186	GRE00087	JUEGO DE 13 BROCAS MARCA "TOTAL" DE TALADRO VERDE	UND	INVENTARIO GRECIA	1	0	0	20
1212	GRE00113	CUTTER	UND	INVENTARIO GRECIA	1	0	0	01
1455	INF00059	TINTA HP GT53 BLACK	UND	INFORMÁTICA O IT	1	0	0	21
1431	UTE00092	PERFORADOR ARTESCO M-73 AZUL (CAP. 25HJS)	UND	UTILES DE ESCRITORIO	1	0	0	22
1416	UTE00087	PIZARRA DE CORCHO "TWINS" 40X30 CM	UND	UTILES DE ESCRITORIO	0	7.551778	0	22
1411	UTE00085	CINTILLO NEGRO X 30 CM X 100 UND	UND	UTILES DE ESCRITORIO	1	0	0	22
1071	PRO00001	KIT REMOVEDOR DE SALITRE + BLOQUEADOR DE SALITRE LOSARO	UND	PROYECTOS	0	33.8983	0	19
1422	ELC00042	GUIRNALDA DE 10 METROS PARA FOCOS, 20 FOCOS POR GUIRNALDA (ACT 001134)	UND	ELECTRICIDAD E ILUMINACIÓN	1	0	0	17
1435	UTE00096	SACAGRAPA ARTICREATIVO	UND	UTILES DE ESCRITORIO	1	0	0	22
1441	UTE00102	FRANCO DE TINTA PARA TECIDO ACRILEX NEGRO 37 ML	UND	UTILES DE ESCRITORIO	1	0	0	22
1448	UTE00109	CONTROL DE TV PHILIPS	UND	UTILES DE ESCRITORIO	1	0	0	22
1428	UTL00032	PAÑO MICROFIBRA EN ROLLO TOTTUS 30X33 X 100 UND	UND	UTILES DE LIMPIEZA	1	0	0	13
1193	GRE00094	SILLAS DE PLASTICO 7 (G0081)	UND	INVENTARIO GRECIA	0	0	0	01
1198	GRE00099	SILLA DE PLASTICO  13 (G0121)	UND	INVENTARIO GRECIA	0	0	0	01
1160	GRE00061	ESCALERA AZUL 2 METROS DE ALTURA "NACIONAL" (G0131)	UND	INVENTARIO GRECIA	1	0	0	01
1161	GRE00062	GARRUCHA 6X2 PARA ANDAMIO (G0058)	UND	INVENTARIO GRECIA	1	0	0	01
1162	GRE00063	GARRUCHA 6X2 PARA ANDAMIO (G0059)	UND	INVENTARIO GRECIA	1	0	0	01
1163	GRE00064	GARRUCHA 6X2 PARA ANDAMIO (G0060)	UND	INVENTARIO GRECIA	1	0	0	01
1164	GRE00065	GARRUCHA 6X2 PARA ANDAMIO (G0061)	UND	INVENTARIO GRECIA	1	0	0	01
1190	GRE00091	SILLAS DE PLASTICO 4 (G0078)	UND	INVENTARIO GRECIA	1	0	0	01
1191	GRE00092	SILLAS DE PLASTICO  5 (G0079)	UND	INVENTARIO GRECIA	1	0	0	01
1192	GRE00093	SILLAS DE PLASTICO 6 (G0080)	UND	INVENTARIO GRECIA	1	0	0	01
1194	GRE00095	SILLAS DE PLASTICO 9 (G0083)	UND	INVENTARIO GRECIA	1	0	0	01
1195	GRE00096	SILLAS DE PLASTICO 10 (G0118)	UND	INVENTARIO GRECIA	1	0	0	01
1196	GRE00097	SILLA DE PLASTICO  11 (G0119)	UND	INVENTARIO GRECIA	1	0	0	01
1197	GRE00098	SILLA DE PLASTICO  12 (G0120)	UND	INVENTARIO GRECIA	1	0	0	01
1199	GRE00100	SILLA DE PLASTICO  15 (G0123)	UND	INVENTARIO GRECIA	1	0	0	01
1200	GRE00101	SILLA DE PLASTICO  16 (G0124)	UND	INVENTARIO GRECIA	1	0	0	01
1201	GRE00102	SILLA DE PLASTICO  17 (G0125)	UND	INVENTARIO GRECIA	1	0	0	01
1202	GRE00103	SILLA DE PLASTICO  18 (G0126)	UND	INVENTARIO GRECIA	1	0	0	01
1203	GRE00104	SILLA DE PLASTICO  19 (G0127)	UND	INVENTARIO GRECIA	1	0	0	01
1204	GRE00105	CINTA DE SEGURIDAD DE COLOR R/AMARILLO	UND	INVENTARIO GRECIA	2	0	0	01
24	UTE00023	TAMPON ARTESCO DACTILAR NEGRO	UND	UTILES DE ESCRITORIO	9	0	0	01
1207	GRE00108	MEZCLADORA DE CONCRETO  13 HP  ACTIVO N° G0002	UND	INVENTARIO GRECIA	1	0	0	01
1208	GRE00109	VIBRADORA DE CONCRETO CON MANGUERA 6MT HONDA ACTIVO N° G0003	UND	INVENTARIO GRECIA	1	0	0	01
1209	GRE00110	VIBROPISÓN  TOYAKY ACTIVO N° G0008	UND	INVENTARIO GRECIA	1	0	0	01
1210	GRE00111	BOMBA ELECTRICA 1/2 HP TOYOMA ACTIVO N° G0010	UND	INVENTARIO GRECIA	1	0	0	01
1211	GRE00112	PLANCHA COMPACTADORA KOHLER ACTIVO N° G0007	UND	INVENTARIO GRECIA	1	0	0	01
1213	GRE00114	PATA CABRA/DIABLO	UND	INVENTARIO GRECIA	2	0	0	01
1214	GRE00115	JUEGOS DE LLAVE TORX MEDIANA DE 9 PIEZAS "UYUSTOOLS" (PDR 000742)	UND	INVENTARIO GRECIA	1	0	0	01
1215	GRE00116	ARNES DE SEGURIDAD  ACTIVO N° G0237	UND	INVENTARIO GRECIA	1	0	0	01
1216	GRE00117	ARNES DE SEGURIDAD SEGPRO ACTIVO N° G0090	UND	INVENTARIO GRECIA	1	0	0	01
1217	GRE00118	ARNES DE SEGURIDAD SEGPRO ACTIVO N° G0091	UND	INVENTARIO GRECIA	1	0	0	01
1218	GRE00119	TACHO IND  (CI 684)	UND	INVENTARIO GRECIA	1	0	0	01
1219	GRE00120	TACHO IND  (CI 685)	UND	INVENTARIO GRECIA	1	0	0	01
1220	GRE00121	TRONZADORA BOSCH ACTIVO N° G0006	UND	INVENTARIO GRECIA	1	0	0	01
1222	GRE00123	SIERRA CIRCULAR  1500W BOSCH ACTIVO N° G0013	UND	INVENTARIO GRECIA	1	0	0	01
1559	PRO00074	ALAMBRE GALVANIZADO N°16	UND	PROYECTOS	0	6.86442	0	19
1580	UTE00119	CUADERNO ANILLADO A-5 COLOR ENTERO IRIS X 160 HOJAS	UND	UTILES DE ESCRITORIO	1	8.8983	0	22
23	UTE00022	BORRADOR ARTESCO GRANDE BLANCO	UND	UTILES DE ESCRITORIO	21	0	0	01
1593	PRO00080	M^2 DE PORCELANATO 60X60 NANO HUESO II 1.44 IMPORT.	UND	PROYECTOS	12.96	17.6695	0	19
1470	ACT00004	ESTANTERIA CROMADA DE 5 NIVELES (ACTIVO N° 000701)	UND	ACTIVOS	1	0	0	07
1471	ACT00005	JUEGO DE TERRAZA 2 SILLAS, 1 SOFA Y 1 MESA DE RATTAN (ACTIVO N° 000711)	UND	ACTIVOS	1	0	0	07
1465	OTR00018	BIDON DE INSECTICIDA HERBAGLIF	UND	OTROS	1	0	0	12
87	UTL00010	LIMPIADOR POETT 4,5 L.	UND	UTILES DE LIMPIEZA	9	11.389839	0	01
20	UTE00019	LAPIZ ARTESCO GRAFITO 2B	UND	UTILES DE ESCRITORIO	71	0	0	01
1205	GRE00106	GRUPO ELECTROGENO 10000 CATINI ACTIVO N° 000719	UND	INVENTARIO GRECIA	0	0	0	01
1429	UTL00033	SAPOLIO MATATODO 360 ML 	UND	UTILES DE LIMPIEZA	0	6.35595	0	13
1283	GRE00184	ALICATE DE ELECTRICISTA	UND	INVENTARIO GRECIA	1	0	0	01
1284	GRE00185	FORMADOR DE EMPAQUETADURA LATA 143 GR	UND	INVENTARIO GRECIA	3	0	0	01
1285	GRE00186	DOBLADORA DE  FIERRO   DE 3/8 , 1/2 , 3/4(TUBO METAL)	UND	INVENTARIO GRECIA	2	0	0	01
1560	PRO00075	CERRADURA DE MANIJA CANTOL, LINEA JAZMIN COLOR NEGRO MATE PARA DORMITORIO	UND	PROYECTOS	0	84.661	0	19
26	UTE00025	EMBALAJE PEGAFAN 2¨X200YDS 770 ROJO CRISTAL	UND	UTILES DE ESCRITORIO	15	0	0	01
38	UTE00037	SACAGRAPA ARTESCO	UND	UTILES DE ESCRITORIO	2	0	0	01
1595	ACT00033	PARRILLA RODANTE DE MADERA CON BANDEJA PLANA Y REJILLA DE 2 ASAS 	UND	ACTIVOS	0	0	0	07
1003	UTE00080	ARCHIVADOR PLASTIFICADO OF LOMO ANCHO NEGRO ARTESCO	UND	UTILES DE ESCRITORIO	16	3.6425097	0	06
1101	GRE00002	POLO MANGA LARGA CUELLO REDONDO CON LOGO	UND	INVENTARIO GRECIA	20	0	0	01
1391	PRO00021	KLIPEN LLAVE DE AGUA FRIA PARA LAVAMANOS 	UND	PROYECTOS	0	253.8347	0	19
1389	PRO00019	KLIPEN INODORO ONE PIECE NEW OLYMPIA BLANCO 4L/6L - ARO - ELONGADO 61 X 40.5 X 46 CM (CODIGO: 11047250)	UND	PROYECTOS	3	295.7627	0	19
1390	PRO00020	KIT DE INSTALACIÓN PREMIUM PARA INODOROS A PISO BLANCO METUSA (CODIGO 11046683)	UND	PROYECTOS	3	59.2373	0	19
735	UTL01004	BOLSA PEQUEÑA VIRUTEX 50X60 (25 U X PQT)	PQT	UTILES DE LIMPIEZA	20	2.57624	0	01
1236	GRE00137	COMBA 1500 g (2) TRAMONTINA	UND	INVENTARIO GRECIA	1	0	0	01
1253	GRE00154	CAJA PORTA  EPP TRUPER ACTIVO N° G0088	UND	INVENTARIO GRECIA	1	0	0	01
1078	PRO00008	DISCO DIAMANTADO CONTINUO DE 4 " UYUSTOOLS	UND	PROYECTOS	0	8.4746	0	19
1255	GRE00156	INYECTOR DE GRASA TRUPER ACTIVO N° G0092	UND	INVENTARIO GRECIA	1	0	0	01
1256	GRE00157	CAMILLA RIGIDA DE PLASTICO  ACTIVO N° G0097	UND	INVENTARIO GRECIA	1	0	0	01
1257	GRE00158	ALICATES DE PRESION UYUSTOOLS ACTIVO N° G0111	UND	INVENTARIO GRECIA	1	0	0	01
1258	GRE00159	ALICATES DE PRESION UYUSTOOLS ACTIVO N° G0112	UND	INVENTARIO GRECIA	1	0	0	01
1260	GRE00161	CORTADOR DE TUBO DE PLASTICO UYUSTOOLS ACTIVO N° G0114	UND	INVENTARIO GRECIA	1	0	0	01
1261	GRE00162	CORTADOR DE TUBO DE PLASTICO TRUPER ACTIVO N° G0115	UND	INVENTARIO GRECIA	1	0	0	01
1262	GRE00163	CORTADOR DE TUBO DE PLASTICO TRUPER ACTIVO N° G0116	UND	INVENTARIO GRECIA	1	0	0	01
1264	GRE00165	BIDON DE COMBUSTIBLE 10 GLN COLOR VERDE  ACTIVO N° G0132	UND	INVENTARIO GRECIA	1	0	0	01
1265	GRE00166	REFLECTOR LED 50W CUBULL ACTIVO N° G0135	UND	INVENTARIO GRECIA	1	0	0	01
1266	GRE00167	REFLECTOR LED 100W OPALUX ACTIVO N° G0136	UND	INVENTARIO GRECIA	1	0	0	01
1267	GRE00168	REFLECTOR LED 100W α- ALFA ACTIVO N° G0137	UND	INVENTARIO GRECIA	1	0	0	01
1268	GRE00169	LIMA DE ACERO MEDIANA 10" TRUPER ACTIVO N° G0140	UND	INVENTARIO GRECIA	1	0	0	01
1269	GRE00170	LIMA DE ACERO MEDIANA 10" TRUPER ACTIVO N° G0141	UND	INVENTARIO GRECIA	1	0	0	01
1270	GRE00171	LIMA DE ACERO MEDIANA 10" TRUPER ACTIVO N° G0142	UND	INVENTARIO GRECIA	1	0	0	01
1271	GRE00172	LIMA DE ACERO MEDIANA 10" TRUPER ACTIVO N° G0143	UND	INVENTARIO GRECIA	1	0	0	01
1272	GRE00173	LIMA DE ACERO MEDIANA 10" TRUPER ACTIVO N° G0144	UND	INVENTARIO GRECIA	1	0	0	01
1273	GRE00174	LIMA DE ACERO MEDIANA 10" TRUPER ACTIVO N° G0145	UND	INVENTARIO GRECIA	1	0	0	01
1274	GRE00175	TIRALÍNEA TRUPER ACTIVO N° G0146	UND	INVENTARIO GRECIA	1	0	0	01
1275	GRE00176	GEOTANQUE DE 10 MIL LITROS QUE INCLUYE GEOMENBRANA HDPE DE 1MM, MALLA GALVANIZADA, LLAVE MENNEKE ACTIVO N° G0179	UND	INVENTARIO GRECIA	1	0	0	01
1276	GRE00177	BRUÑA CANTO DE METAL COMERCIAL ACTIVO N° G0183	UND	INVENTARIO GRECIA	1	0	0	01
1277	GRE00178	HILO PARA PESCA COLOR AZUL PRETUL ACTIVO N° G0186	UND	INVENTARIO GRECIA	1	0	0	01
1282	GRE00183	CONOS DE 70 CM	UND	INVENTARIO GRECIA	22	0	0	01
1077	PRO00007	BROCA PARA MEZLADORA SDS PLUS	UND	PROYECTOS	0	18.6441	0	19
1076	PRO00006	DISCO COPA	UND	PROYECTOS	0	8.4746	0	19
1250	GRE00151	TALADRO VERDE MARCA TOTAL MODELO TG109136	UND	INVENTARIO GRECIA	1	0	0	20
1392	PRO00022	GRAIMAN PORCELANATO ESMALTADO GREIN MATE 2X120 CM EN M^2	UND	PROYECTOS	0	74.1525	0	19
1081	PRO00011	JUEGO DE BROCA COPA DIAMANTADO PARA CERAMICA X 5 PZS UYUSTOOLS	UND	PROYECTOS	0	74.5763	0	19
1080	PRO00010	BADILEJO DE ALBAÑIL	UND	PROYECTOS	0	11.0169	0	19
1079	PRO00009	DISCO DIAMANTADO CONTINUO DE 7" UYUSTOOLS	UND	PROYECTOS	0	19.0678	0	19
1075	PRO00005	LIJAR AL AGUA GRANO : 120	UND	PROYECTOS	0	1.2712	0	19
1073	PRO00003	LIJAR AL AGUA GRANO: 150	UND	PROYECTOS	0	1.2712	0	19
1259	GRE00160	ALICATES DE PRESION UYUSTOOLS ACTIVO N° G0113	UND	INVENTARIO GRECIA	0	0	0	01
1287	GRE00188	DISCO DIAMANTADO SEGMENTADO PARA CONCRETO KAMASA 7"	UND	INVENTARIO GRECIA	0	0	0	01
1263	GRE00164	CORTADOR DE TUBO DE PLASTICO TRUPER ACTIVO N° G0117	UND	INVENTARIO GRECIA	0	0	0	01
1278	GRE00179	APLICADOR  DE SIKA SALCHICHA CHEMA ACTIVO N° G0187	UND	INVENTARIO GRECIA	0	0	0	01
1573	ACT00029	SOMBRILLA DE TERRAZA MARCA ORANGE (ACTIVO N° 001149)	UND	ACTIVOS	1	0	0	07
1572	ACT00028	SOMBRILLA DE TERRAZA MARCA ORANGE (ACTIVO N° 001148)	UND	ACTIVOS	1	0	0	07
1571	ACT00027	SOMBRILLA DE TERRAZA MARCA ORANGE (ACTIVO N° 001147)	UND	ACTIVOS	1	0	0	07
1570	ACT00026	SOMBRILLA DE TERRAZA MARCA ORANGE (ACTIVO N° 001146)	UND	ACTIVOS	1	0	0	07
1561	PRO00076	KG DE CLAVOS PARA MADERA O CONCRETO CON CABEZA DE 2" 	UND	PROYECTOS	0	5.5085	0	19
1581	ACT00032	SILLA ATLANTIS ECO GIRATORIA (ACTIVO N° 001152)	UND	ACTIVOS	0	114.4068	0	07
1587	INF00074	TONER HP # 230X (W2300X) L.J. NEGRO 7500 PÁG	UND	INFORMÁTICA O IT	0	677.1186	0	21
1316	GRE00217	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0151	UND	INVENTARIO GRECIA	1	0	0	01
1320	GRE00221	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0155	UND	INVENTARIO GRECIA	1	0	0	01
1321	GRE00222	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0156	UND	INVENTARIO GRECIA	1	0	0	01
1322	GRE00223	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0157	UND	INVENTARIO GRECIA	1	0	0	01
1323	GRE00224	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0158	UND	INVENTARIO GRECIA	1	0	0	01
1324	GRE00225	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0159	UND	INVENTARIO GRECIA	1	0	0	01
1325	GRE00226	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0160	UND	INVENTARIO GRECIA	1	0	0	01
1326	GRE00227	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0161	UND	INVENTARIO GRECIA	1	0	0	01
1327	GRE00228	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0162	UND	INVENTARIO GRECIA	1	0	0	01
1328	GRE00229	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0163	UND	INVENTARIO GRECIA	1	0	0	01
1330	GRE00231	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0165	UND	INVENTARIO GRECIA	1	0	0	01
1331	GRE00232	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0166	UND	INVENTARIO GRECIA	1	0	0	01
1332	GRE00233	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0167 MALOGRADO	UND	INVENTARIO GRECIA	1	0	0	01
1333	GRE00234	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0168	UND	INVENTARIO GRECIA	1	0	0	01
1335	GRE00236	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0171	UND	INVENTARIO GRECIA	1	0	0	01
1336	GRE00237	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0172	UND	INVENTARIO GRECIA	1	0	0	01
1337	GRE00238	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0173 MALOGRADO	UND	INVENTARIO GRECIA	1	0	0	01
1338	GRE00239	CONDUCTOR INDUSTRIAL TOMA CORRIENTE EMBRA 2P+T 16A MENNEKE ACTIVO N° G0174	UND	INVENTARIO GRECIA	1	0	0	01
1349	GRE00250	EXTENSION AMARILLA	UND	INVENTARIO GRECIA	0	0	0	01
1348	GRE00249	AMOLADORA DE 4" CON SIERRA DENTADA	UND	INVENTARIO GRECIA	0	0	0	01
1347	GRE00248	AMOLADORA DE 7" CON SIERRA SEGMENTADA	UND	INVENTARIO GRECIA	0	0	0	01
1319	GRE00220	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0154	UND	INVENTARIO GRECIA	0	0	0	01
1346	GRE00247	ENCHUFE TRIPLE INDUSTRIAL "PULPO"	UND	INVENTARIO GRECIA	0	0	0	01
1334	GRE00235	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0170	UND	INVENTARIO GRECIA	0	0	0	01
1329	GRE00230	CONDUCTOR INDUSTRIAL ENCHUFE MACHO 2P+T 16A MENNEKE ACTIVO N° G0164	UND	INVENTARIO GRECIA	0	0	0	01
1343	GRE00244	MANGUERA PARA NIVEL DE 10 M	UND	INVENTARIO GRECIA	0	0	0	01
1344	GRE00245	RASPIN ACTIVO N° 000752	UND	INVENTARIO GRECIA	0	0	0	01
1345	GRE00246	PLANCHA DE ALBAÑIL	UND	INVENTARIO GRECIA	0	0	0	01
1102	GRE00003	CHALECOS DE TELA NARANJAS, MALLA SEGPRO	UND	INVENTARIO GRECIA	4	0	0	01
1103	GRE00004	CORTAVIENTOS DRILL ARABE	UND	INVENTARIO GRECIA	7	0	0	01
1105	GRE00006	TRAJE TYBEX	UND	INVENTARIO GRECIA	18	0	0	01
1106	GRE00007	TAFILETE PARA AJUSTAR CASCOS	UND	INVENTARIO GRECIA	17	0	0	01
1107	GRE00008	LENTES DE SEGURIDAD OSCURO Y CLARO	UND	INVENTARIO GRECIA	41	0	0	01
1108	GRE00009	PAR DE RODILLERAS	UND	INVENTARIO GRECIA	1	0	0	01
1109	GRE00010	FILTRO DE MASCARILLA, PARTICULAS 3M	UND	INVENTARIO GRECIA	4	0	0	01
1110	GRE00011	SUJETADOR O CLIPS PARA GUANTES GLOVES	UND	INVENTARIO GRECIA	12	0	0	01
1111	GRE00012	VARILLA DE SEGURIDAD O BARRA RETRACTIL	UND	INVENTARIO GRECIA	18	0	0	01
1112	GRE00013	GUANTES ANTICORTE CUTS 5 BLANCOS	UND	INVENTARIO GRECIA	2	0	0	01
1114	GRE00015	GUANTES BADANA SEGPRO AMARILLOS	UND	INVENTARIO GRECIA	8	0	0	01
1115	GRE00016	GUANTES BADANA SEGPRO BLANCOS	UND	INVENTARIO GRECIA	25	0	0	01
1116	GRE00017	ZAPATO DE SEGURIDAD, BOTIN PUNTA DE ACERO MINER	UND	INVENTARIO GRECIA	12	0	0	01
1117	GRE00018	OREJERAS VERDES O TAPONES AUDITIVOS  SEGPRO	UND	INVENTARIO GRECIA	21	0	0	01
1118	GRE00019	MASCARILLAS M95 C/ VALVULA DE EXHALACION 3M	UND	INVENTARIO GRECIA	4	0	0	01
1119	GRE00020	MALLA DE SEGURIDAD NARANJA SEGPRO	UND	INVENTARIO GRECIA	8	0	0	01
1120	GRE00021	CASCO DE SEGURIDAD TRIDENTE COLOR AM/ROJO/NARANJA	UND	INVENTARIO GRECIA	23	0	0	01
1121	GRE00022	PAR DE OREJERAS STEELPRO AMARILLAS	UND	INVENTARIO GRECIA	1	0	0	01
1122	GRE00023	ABRAZADERA BLANCA DE 90MM A 1/2 - CONCYSSA	UND	INVENTARIO GRECIA	2	0	0	01
1123	GRE00024	STICKERS DE SEGURIDAD	UND	INVENTARIO GRECIA	14	0	0	01
1124	GRE00025	GUANTE PARA SOLDAR	UND	INVENTARIO GRECIA	1	0	0	01
1125	GRE00026	PAR DE ESCARPINES PARA SOLDADOR	UND	INVENTARIO GRECIA	2	0	0	01
1126	GRE00027	MANDIL PARA SOLDAR	UND	INVENTARIO GRECIA	2	0	0	01
1127	GRE00028	TUBO CODO DE 2" 45MM	UND	INVENTARIO GRECIA	11	0	0	01
1128	GRE00029	RASTRILLO METAL (PDR 000786)	UND	INVENTARIO GRECIA	1	0	0	01
1129	GRE00030	RASTRILLO METAL (PDR 000785)	UND	INVENTARIO GRECIA	1	0	0	01
1154	GRE00055	BARRETA HEXAGONAL (G0148)	UND	INVENTARIO GRECIA	1	0	0	01
1156	GRE00057	CIZALLA "UYUSTOOLS" (G0041)	UND	INVENTARIO GRECIA	1	0	0	01
1157	GRE00058	CIZALLA "UYUSTOOLS" (G0042)	UND	INVENTARIO GRECIA	1	0	0	01
1165	GRE00066	NIVELADOR PARA ANDAMIO (G0062)	UND	INVENTARIO GRECIA	1	0	0	01
1166	GRE00067	NIVELADOR PARA ANDAMIO (G0063)	UND	INVENTARIO GRECIA	1	0	0	01
1167	GRE00068	NIVELADOR PARA ANDAMIO (G0064)	UND	INVENTARIO GRECIA	1	0	0	01
1168	GRE00069	NIVELADOR PARA ANDAMIO (G0065)	UND	INVENTARIO GRECIA	1	0	0	01
1169	GRE00070	NIVELADOR PARA ANDAMIO (G0066)	UND	INVENTARIO GRECIA	1	0	0	01
1170	GRE00071	NIVELADOR PARA ANDAMIO (G0067)	UND	INVENTARIO GRECIA	1	0	0	01
1171	GRE00072	NIVELADOR PARA ANDAMIO (G0068)	UND	INVENTARIO GRECIA	1	0	0	01
1172	GRE00073	NIVELADOR PARA ANDAMIO (G0069)	UND	INVENTARIO GRECIA	1	0	0	01
1173	GRE00074	BOLSA DE FRAGUA EXTRAFUERTE	UND	INVENTARIO GRECIA	7	0	0	01
1174	GRE00075	VALVULA DE AIRE BRIDADA TRIPLE EFECT. HIERRO DUCTIL 50MM (2") PN16 C-ITALY	UND	INVENTARIO GRECIA	2	0	0	01
1175	GRE00076	PACK DE BISAGRAS NIQUEL	UND	INVENTARIO GRECIA	1	0	0	01
1176	GRE00077	SEPARADOR DE CONCRETO	UND	INVENTARIO GRECIA	177	0	0	01
1177	GRE00078	LLAVE DE 3 PUNTAS MARCA ROME (G0220)	UND	INVENTARIO GRECIA	1	0	0	01
1178	GRE00079	BUJIA	UND	INVENTARIO GRECIA	1	0	0	01
1179	GRE00080	WINCHA TOPOGRAFICO DE 100 M TRUPER (PDR 000736)	UND	INVENTARIO GRECIA	1	0	0	01
1180	GRE00081	WINCHA TOPOGRAFICO DE 50 M UYUSTOOLS(GRE G0049)	UND	INVENTARIO GRECIA	1	0	0	01
1181	GRE00082	PROBETA DE PRUEBA PARA CONCRETO AMARILLO (1) (G0051)	UND	INVENTARIO GRECIA	1	0	0	01
1182	GRE00083	PROBETA DE PRUEBA PARA CONCRETO AMARILLO (2) (G0052)	UND	INVENTARIO GRECIA	1	0	0	01
1183	GRE00084	PROBETA DE PRUEBA PARA CONCRETO AMARILLO (3) (G0053)	UND	INVENTARIO GRECIA	1	0	0	01
1184	GRE00085	PROBETA DE PRUEBA PARA CONCRETO AMARILLO (4) (G0054)	UND	INVENTARIO GRECIA	1	0	0	01
1185	GRE00086	PROBETA DE PRUEBA PARA CONCRETO AMARILLO (5) (G0055)	UND	INVENTARIO GRECIA	1	0	0	01
1281	GRE00182	ESCOBA DE PAJA	UND	INVENTARIO GRECIA	2	0	0	01
1187	GRE00088	SILLAS DE PLASTICO  1 (G0075)	UND	INVENTARIO GRECIA	1	0	0	01
1188	GRE00089	SILLAS DE PLASTICO 2 (G0076)	UND	INVENTARIO GRECIA	1	0	0	01
1189	GRE00090	SILLAS DE PLASTICO 3 (G0077)	UND	INVENTARIO GRECIA	1	0	0	01
1221	GRE00122	PISTOLA DE CALOR  STANLEY ACTIVO N° G0004	UND	INVENTARIO GRECIA	1	0	0	01
1223	GRE00124	MARTILLO DE DEMOLEDOR SDS DE 1500W BOSCH ACTIVO N° G0016	UND	INVENTARIO GRECIA	1	0	0	01
1224	GRE00125	ATORNILLADOR/TALADRO DE PERCUCION A BATERIA BOSCH ACTIVO N° 000723	UND	INVENTARIO GRECIA	1	0	0	01
1227	GRE00128	CARRETILLAS 1 TRUPER ACTIVO N° G0018	UND	INVENTARIO GRECIA	1	0	0	01
1228	GRE00129	CARRETILLAS 2 TRUPER ACTIVO N° G0019	UND	INVENTARIO GRECIA	1	0	0	01
1229	GRE00130	CARRETILLAS 3 TRUPER ACTIVO N° G0020	UND	INVENTARIO GRECIA	1	0	0	01
1159	GRE00060	ESCALERA AZUL 2 METROS DE ALTURA "NACIONAL" (G0130)	UND	INVENTARIO GRECIA	0	0	0	01
1104	GRE00005	GUANTES DE JEBE NEGROS	UND	INVENTARIO GRECIA	13	0	0	01
1226	GRE00127	SOPLADORA DE AIRE MAKITA ACTIVO N° G0005	UND	INVENTARIO GRECIA	0	0	0	01
1562	PRO00077	TAPON MACHO 1.5" PARA PISCINA SP1022C"	UND	PROYECTOS	0	38.1356	0	19
1582	INF00069	MOUSE LOGITECH ALAMBRICO MK120 (ACTIVO N° 0001153)	UND	INFORMÁTICA O IT	0	19.9153	0	21
1155	GRE00056	BARRETA HEXAGONAL (G0149)	UND	INVENTARIO GRECIA	0	0	0	01
1113	GRE00014	GUANTES G-FLEX SEGPRO ROJOS	UND	INVENTARIO GRECIA	9	0	0	01
1230	GRE00131	CARRETILLAS 5 TRUPER ACTIVO N° G0022	UND	INVENTARIO GRECIA	1	0	0	01
1231	GRE00132	CARRETILLAS 6 TRUPER ACTIVO N° G0023	UND	INVENTARIO GRECIA	1	0	0	01
1232	GRE00133	CARRETILLAS 7 TRUPER ACTIVO N° G0024	UND	INVENTARIO GRECIA	1	0	0	01
1233	GRE00134	CARRETILLAS 8 TRUPER ACTIVO N° G0025	UND	INVENTARIO GRECIA	1	0	0	01
1234	GRE00135	BALDE DE PRESION  PARA PRUEBAS HIDRAULICAS COMERCIAL ACTIVO N° G0034	UND	INVENTARIO GRECIA	1	0	0	01
1235	GRE00136	COMBA 1500 g (2) TRAMONTINA ACTIVO N° G0035	UND	INVENTARIO GRECIA	1	0	0	01
1237	GRE00138	COMBA 4KG MANGO LARGO DEXTER ACTIVO N° G0036 MALOGRADO	UND	INVENTARIO GRECIA	1	0	0	01
1238	GRE00139	ARCO SIERRA PRETUL ACTIVO N° 000758	UND	INVENTARIO GRECIA	1	0	0	01
1239	GRE00140	ALICATES UYUSTOOLS ACTIVO N° G0037	UND	INVENTARIO GRECIA	1	0	0	01
1240	GRE00141	ALICATES UYUSTOOLS ACTIVO N° G0038	UND	INVENTARIO GRECIA	1	0	0	01
1241	GRE00142	ALICATES UYUSTOOLS ACTIVO N° G0039	UND	INVENTARIO GRECIA	1	0	0	01
1242	GRE00143	ALICATE	UND	INVENTARIO GRECIA	1	0	0	01
1243	GRE00144	INFLADOR BOMBA DE AIRE- MANUAL INECO ACTIVO N° G0040	UND	INVENTARIO GRECIA	1	0	0	01
1245	GRE00146	LLAVE STILSON 10" UYUSTOOLS ACTIVO N° G0044	UND	INVENTARIO GRECIA	1	0	0	01
1246	GRE00147	TARRAJA PARA TUBO 1/2"   COMERCIAL ACTIVO N° G0047	UND	INVENTARIO GRECIA	1	0	0	01
1247	GRE00148	TARRAJA PARA TUBO 3/8" COMERCIAL ACTIVO N° G0048	UND	INVENTARIO GRECIA	1	0	0	01
1248	GRE00149	CONO DE ABRAMS PLANCHA Y VARILLA LISA COMERCIAL ACTIVO N° G0050	UND	INVENTARIO GRECIA	1	0	0	01
1249	GRE00150	JUEGO DE LLAVE MIXTAS DE 11PIEZAS 6mm A 19mm  FERRAWYY ACTIVO N° G0071	UND	INVENTARIO GRECIA	1	0	0	01
1251	GRE00152	TIJERA HOJALATERA 10" UYUSTOOLS ACTIVO N° G0073	UND	INVENTARIO GRECIA	1	0	0	01
1252	GRE00153	MARTILLO TRAMONTINA	UND	INVENTARIO GRECIA	1	0	0	01
1279	GRE00180	CABLE VULCANIZADA NEGRO CON RAYA ANARANJADO 2X10 /INDECO- 70 METROS	UND	INVENTARIO GRECIA	1	0	0	01
1280	GRE00181	CABLE VULCANIZADA NEGRO CON RAYA ANARANJADO 2X10 /INDECO - 30 METROS	UND	INVENTARIO GRECIA	1	0	0	01
1393	PRO00023	PORTOBELLO PORCELANATO ESMALTADO MOONLIGHT OFF WHITE MATE 59.85X119.85 CM 1.43 X CAJA (CODIGO 11044969)	UND	PROYECTOS	5	202.3898	0	19
1563	PRO00078	ADAPTADOR P/MANGUERA 1.5 X 1.5 X 1 1/4 SPX1091-Z7	UND	PROYECTOS	0	42.3729	0	19
1225	GRE00126	ROTOMARTILLO  1250W TE-RH32 4F EINHELL ACTIVO N° 000724	UND	INVENTARIO GRECIA	0	0	0	01
1158	GRE00059	REGLA ESCUADRA DE 16" x 24" (G0046)	UND	INVENTARIO GRECIA	0	0	0	01
1254	GRE00155	COMBA DE GOMA TRUPER ACTIVO N° G0089	UND	INVENTARIO GRECIA	0	0	0	01
1457	INF00061	TINTA HP GT52 CYAN	UND	INFORMÁTICA O IT	1	0	0	21
1409	PRO00039	YESO 1KG	UND	PROYECTOS	0	4.1525	0	19
1408	PRO00038	BROCHA TUM	UND	PROYECTOS	0	31.3559	0	19
1407	PRO00037	RODDILLO	UND	PROYECTOS	0	16.0169	0	19
1406	PRO00036	LIJA FIERRO	UND	PROYECTOS	0	2.1186	0	19
1405	PRO00035	SELLADOR M	UND	PROYECTOS	0	77.9661	0	19
1244	GRE00145	LLAVE FRANCESA UYUSTOOLS ACTIVO N° P000747	UND	INVENTARIO GRECIA	0	0	0	01
1403	PRO00033	AMERICAN	UND	PROYECTOS	0	376.2712	0	19
1402	PRO00032	CRUCETAS	UND	PROYECTOS	0	16.0169	0	19
1401	PRO00031	FRAGUA PARA CERÁMICAS O PORCELANATOS CELIMA MEDANO 1KG	UND	PROYECTOS	0	10.0847	0	19
1400	PRO00030	PEGAMENTO CHEMA	UND	PROYECTOS	0	40.1695	0	19
1427	UTL00031	PAÑO SECATODO SCOTCH-BRITE AMARILLO	UND	UTILES DE LIMPIEZA	0	0	0	13
1398	PRO00028	KLIPEN ESPEJO SIDNEY 2 ORGANICOS 92X60CM.	UND	PROYECTOS	0	185.5932	0	19
1397	PRO00027	WEBER FRAGUA COLOR PLUS HUESO (BOLSA)	UND	PROYECTOS	0	8.378	0	19
1399	PRO00029	CAJAS JASPER PORCELANATO MIX CEMENTICIO 60X120CM 1.43M2	UND	PROYECTOS	0	157.4153	0	19
1395	PRO00025	VAINSA LAVATORIO BOWL BELLINI ARMY GREEN	UND	PROYECTOS	0	338.9025	0	19
1456	INF00060	TINTA HP GT52 MAGENTA	UND	INFORMÁTICA O IT	1	0	0	21
1575	ACT00031	SOMBRILLA DE TERRAZA MARCA ORANGE (ACTIVO N° 001151)	UND	ACTIVOS	1	0	0	07
1412	UTE00086	CINTILLO NEGRO X 20 CM X 100 UND	UND	UTILES DE ESCRITORIO	0.75	0	0	22
1436	UTE00097	TAMPON TRODAT DACTILAR NEGRO	UND	UTILES DE ESCRITORIO	1	0	0	22
1423	UTE00089	PILAS ALCALINAS DURACELL AA	UND	UTILES DE ESCRITORIO	2	2.9551	0	22
1437	UTE00098	CINTA DE AGUA COLOR MORADO	UND	UTILES DE ESCRITORIO	1	0	0	22
1438	UTE00099	FRASCO DE PINTURA LIZ BRILLO VERDE OSCURO 50 ML	UND	UTILES DE ESCRITORIO	1	0	0	22
1442	UTE00103	FRANCO DE TINTA PARA TECIDO ACRILEX BLANCO 37 ML	UND	UTILES DE ESCRITORIO	1	0	0	22
1460	MKT00060	PORTABROCHURE DE DE 6 PISOS EN MALETIN METÁLICO PLOMO (ACTIVO N° 001132)	UND	UTILES DE MARKETING	1	0	0	11
1417	UTE00088	PORTAFOTOCHECK VERTICAL TRANSPARENTE	UND	UTILES DE ESCRITORIO	115	0.3898	0	22
1394	PRO00024	WEBWER FRAGUA COLOR PLUS MEDIANO BOLSA 1KG	UND	PROYECTOS	0	8.4068	0	19
1574	ACT00030	SOMBRILLA DE TERRAZA MARCA ORANGE (ACTIVO N° 001150)	UND	ACTIVOS	1	0	0	07
1432	UTE00093	GRAPAS ARTICREATIVO 5000 PZAS	UND	UTILES DE ESCRITORIO	0	0	0	22
1583	INF00070	MOUSE LOGITECH M170 INALAMBRICO (ACTIVO N° 0001154)	UND	INFORMÁTICA O IT	0	30.5085	0	21
1589	INF00076	TONER HP # 230X (W2303X) L.J. MAGENTA 5500 PÁG	UND	INFORMÁTICA O IT	0	792.3729	0	21
1464	OTR00017	PARASOL O PROTECTOR DE BLOQUE SOLAR 	UND	OTROS	1	0	0	12
1396	PRO00026	PAMESA CERAMICO ESMALTADO ELEGANZA SAGIO MATE 33X100CM 2XCAJ EN M^2	UND	PROYECTOS	0	109.322	0	19
1404	PRO00034	TEMPLE MAJESTAD X 25 KG	UND	PROYECTOS	0	30.0847	0	19
1472	ACT00006	MUEBLE AUXILIAR DE TERRAZA MELAMINE MARRON (ACTIVO N| 000710)	UND	ACTIVOS	1	0	0	07
1473	ACT00007	SILLA DE RATAN MARRON CON NEGRO (ACTIVO N° 000704)	UND	ACTIVOS	1	0	0	07
1474	ACT00008	SILLA DE RATAN MARRON CON NEGRO (ACTIVO N° 000705)	UND	ACTIVOS	1	0	0	07
1475	ACT00009	SILLA DE RATAN MARRON CON NEGRO (ACTIVO N° 000706)	UND	ACTIVOS	1	0	0	07
1476	ACT00010	SILLA DE RATAN MARRON CON NEGRO (ACTIVO N° 000707)	UND	ACTIVOS	1	0	0	07
1477	ACT00011	SILLA DE RATAN MARRON CON NEGRO (ACTIVO N° 000708)	UND	ACTIVOS	1	0	0	07
1478	ACT00012	SILLA DE RATAN MARRON CON NEGRO (ACTIVO N° 000709)	UND	ACTIVOS	1	0	0	07
1479	ACT00013	VENTILADOR ORANGE INDUSTRIAL PLATEADO CON 3 FORMAS DE USO, INCLUYE SOPORTES (ACTIVO N° 000926)	UND	ACTIVOS	1	0	0	07
1466	OTR00019	SILLA PLASTICO NEGRA GRANDE 	UND	OTROS	1	0	0	12
1485	MKT00063	PARANTE PUBLICITARIO PDR PUERTO PALMERAS	UND	UTILES DE MARKETING	1	0	0	11
1486	MKT00064	CARTEL PUBLICITARIO PDR PUERTO MADERO	UND	UTILES DE MARKETING	2	0	0	11
1480	ACT00014	MOCHILA FUMIGADORA MR GREEN (ACTIVO N° 001138)	UND	ACTIVOS	1	0	0	07
1481	ACT00015	ESCRITORIO ORANGE DE VIDRIO BERLIN BLANCO 110X60 (ACTIVO N° 000702)	UND	ACTIVOS	1	0	0	07
1482	ACT00016	ESCRITORIO ORANGE DE VIDRIO BERLIN BLANCO 110X60 (ACTIVO N° 000703)	UND	ACTIVOS	1	0	0	07
1483	ACT00017	TELEVISOR PHILIPS 42" MODELO 43PFD58136 SERIE SM1A1952007435 (ACTIVO N° 001139)	UND	ACTIVOS	1	0	0	07
1484	ACT00018	TACHO DE BASURA EN MALLA (ACTIVO N° 001140)	UND	ACTIVOS	1	0	0	07
1487	MKT00065	JUEGO DE LETRAS MEDIANO "PALMA DEL RIO"	UND	UTILES DE MARKETING	1	0	0	11
1488	MKT00066	JUEGO DE LETRAS PEQUEÑO "INMOBILIARIA"	UND	UTILES DE MARKETING	1	0	0	11
1489	UTL00034	BALDE AZUL 9 LITROS  MARCA REY	UND	UTILES DE LIMPIEZA	1	0	0	13
1490	UTL00035	PAPEL HIGIENICO SUAVE	UND	UTILES DE LIMPIEZA	6	0	0	13
1467	OTR00020	PINCEL GRUESO ROJO	UND	OTROS	1	0	0	12
1463	UTE00111	CINTILLO NEGRO X 25 CM X 100 UND	UND	UTILES DE ESCRITORIO	0.5	0	0	22
1469	OTR00022	EXTENSION AMARILLA DAÑADA 3 METROS	UND	OTROS	1	0	0	12
1498	PRO00048	PISOS DE MARMOL DE 1.22 X 0.93 METROS	UND	PROYECTOS	2	0	0	19
1497	PRO00047	TABLAS PARA PISO PEQUEÑAS DE MATERIAL OSB 1.22 METROS X DIFERENTE ANCHO	UND	PROYECTOS	6	0	0	19
1496	PRO00046	PISOS DE MARMOL DE 1.51 X 0.54 METROS	UND	PROYECTOS	1	0	0	19
1495	PRO00045	TABLAS PARA PISO MEDIANAS DE MATERIAL OSB 1.60 METROS X 1.26 METROS	UND	PROYECTOS	5	0	0	19
1494	PRO00044	PISOS DE MARMOL DE 2.40 X 1.26 METROS	UND	PROYECTOS	3	0	0	19
1492	PRO00042	ESTRUCTURA METÁLICA DE FORMA RECTANGULAR PARA PISOS 1.69 X 1.22 METROS	UND	PROYECTOS	5	0	0	19
1525	ELC00043	FOCO CALIDO MDE 25W EN FSL	UND	ELECTRICIDAD E ILUMINACIÓN	0	9.322	0	17
1491	PRO00041	ESTRUCTURA METÁLICA DE FORMA RECTANGULAR PARA PISOS 2.50 X 1.22 METROS	UND	PROYECTOS	2	0	0	19
1493	PRO00043	TABLAS PARA PISO DE MATERIAL OSB 2.40 X 1.26 METROS	UND	PROYECTOS	1	0	0	19
1502	PAQ00013	SPRAY BLANCO BRILLANTE C&A	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	5.5085	0	18
1504	ACT00020	CARGADOR DE PARED DUAL USB "G MOBILE" (ACTIVO N° 001142)	UND	ACTIVOS	1	0	0	07
1503	ACT00019	SOPLADOR-ASPIRADOR PORTATIL PLOMO TERASOPLA  INALAMBRICO (5 TIPOS DE CABEZAL, CABLE USB-C - CEPILLO INTERIOR CON RECIPIENTE) (ACTIVO N° 001141)	UND	ACTIVOS	1	0	0	07
1499	MKT00067	TOLDO COLOR BEIGE 3X3	UND	UTILES DE MARKETING	3	0	0	11
1500	MKT00068	MUEBLE NEGRO PALMA DEL RIO "BASE PARA MAQUETA"	UND	UTILES DE MARKETING	1	0	0	11
1501	MKT00069	MAQUETA PDR BASE BLANCA	UND	UTILES DE MARKETING	1	0	0	11
1509	OTR00023	ESCARAPELA DE AREQUIPA DE 1M DE DIAMETRO	UND	OTROS	1	33.8983	0	12
1506	HER00024	CINTA AISLANTE SHURTAPE	UND	HERRAMIENTAS Y FERRETERÍA	1	3.3898	0	14
1505	HER00023	CINTA DUCTIL DE EMBALAJE GRIS TAPE TRUPER	UND	HERRAMIENTAS Y FERRETERÍA	1	5.9322	0	14
1510	HER00025	BROCHA DE 6"	UND	HERRAMIENTAS Y FERRETERÍA	0	15.2542	0	14
1508	ACT00023	TALADRO INALAMBRICO 55N MARCA TOTAL (INCLUYE CARGADOR, ESTUCHE, JUEGO DE BROCAS Y TORNILLOS, 2 BATERIAS) (ACTIVO N° 001143)	UNIDAD	ACTIVOS	1	169.4915	0	07
1517	PRO00054	CUÑAS DE NIVELACIÓN REDLINE X100 UNID	UND	PROYECTOS	0	57.5424	0	19
1518	PRO00055	ANCLAS DE NIVELACIÓN REDLINE 1MM X100 UNID	UND	PROYECTOS	0	38.0508	0	19
1511	PAQ00014	PINTURA SUPER GLOSS CPP NEGRO 1GL	UND	PINTURAS, ADHESIVOS Y QUÍMICOS	0	10.1695	0	18
1512	HER00026	TEMPLE MAJESTAD X 5 KG	UND	HERRAMIENTAS Y FERRETERÍA	0	63.5593	0	14
1514	PRO00051	M^2 DE PIEDRA ANDESITA GRIS IRREULAR TAMAÑO PEQUEÑO CINCELADA	UND	PROYECTOS	0	25	0	19
1520	PRO00057	FRAGUA PARA CERÁMICAS O PORCELANATOS CELIMA ALUMINIO 1KG	UND	PROYECTOS	0	10.9322	0	19
1507	PRO00049	KIT MICROCEMENTO COLOR HUESO (2 LITROS PRIMERO ACRILICO + 2 BOLSAS DE BASE NIVELADORA  X 5 KG CON 2 ACRYL +1 BOLSA MICROCEMENTO 5KG + 2  SELLADOR ACRILICO 1LT)	UNIDAD	PROYECTOS	0	211.8729	0	19
1564	PRO00079	PLANCHA TRIPLEY	UND	PROYECTOS	0	22.8814	0	19
1513	PRO00050	SOGA RUSTICA O SISAL DE 1 PULGADA	UND	PROYECTOS	0	745.7627	0	19
1590	INF00077	TONER HP # 230A W2302A L.J. AMARILLO 1800 P	UND	INFORMÁTICA O IT	0	402.5424	0	21
1524	HER00027	BROCHA DE 2"	UND	HERRAMIENTAS Y FERRETERÍA	0	4.661	0	14
1528	PRO00062	DISPENSADOR DE JABÓN LÍQUIDO ELITE PROFESSIONAL EVOLUTION 800ML BLANCO	UND	PROYECTOS	0	73.1356	0	19
1523	UTL00037	DESATORADOR MR CLEANER BOTELLA DE 1L	UND	UTILES DE LIMPIEZA	0	12.7119	0	13
1527	PRO00061	DISPENSADOR DE PAPEL HIGIÉNICO JUMBO EBRIEL NEGRO 27X27CM	UND	PROYECTOS	0	44.661	0	19
1530	PRO00064	CONECTOR 220VCA	UND	PROYECTOS	0	6.7797	0	19
1522	PRO00059	BATERIA PARA AMOLADORA BOSCH	UND	PROYECTOS	0	152.5424	0	19
1584	INF00071	MOUSE LOGITECH M170 INALAMBRICO (ACTIVO N° 0001155)	UND	INFORMÁTICA O IT	0	30.5085	0	21
940	UTL00026	JABON LIQUIDO PROLIMPIA GALON	UND	UTILES DE LIMPIEZA	0	15.2542	0	01
1555	PRO00070	BISAGRAS DE ACERO INOXIDABLE DE 5 PULG	UND	PROYECTOS	0	21.1864	0	19
1534	ELC00044	FOCO LED GLOBO E27 15W LUZ CÁLIDA ORANGE	UND	ELECTRICIDAD E ILUMINACIÓN	4	14.322	0	17
1576	UTL00039	SECADOR DE SERVICIOS DE TELA 	UND	UTILES DE LIMPIEZA	2	3.3898	0	13
1537	INF00068	BOLSA DE TINTA EPSON T01D200 AMARILLO	UND	INFORMÁTICA O IT	0	444.9153	0	21
1536	INF00067	BOLSA DE TINTA EPSON T01D200 MAGENTA	UND	INFORMÁTICA O IT	0	444.9153	0	21
1535	INF00066	BOLSA DE TINTA EPSON T01D200 CYAN	UND	INFORMÁTICA O IT	0	444.9153	0	21
1538	UTL00038	GUANTES AMARILLOS VIRUTEX CORRUGADOS	UND	UTILES DE LIMPIEZA	4	7.2034	0	13
985	INF00045	TINTA EPSON 544 MAGENTA	UND	INFORMÁTICA O IT	1	13.98305	0	01
984	INF00044	TINTA EPSON 544 AMARILLO	UND	INFORMÁTICA O IT	0	27.9661	0	01
1585	INF00072	TECLADO LOGITECH MK120 ALAMBRICO  (ACTIVO N° 0001156)	UND	INFORMÁTICA O IT	0	19.9153	0	21
1588	INF00075	TONER HP # 230X (W2301X) L.J. CYAN 5500 PÁG	UND	INFORMÁTICA O IT	0	792.3729	0	21
1541	PRO00069	REGISTRO ROSCADO DE 4 " VAINSA DE ACERO INOXIDABLE	UND	PROYECTOS	0	72.0339	0	19
1539	PRO00067	GALON DE PINTURA GLOSS COLOR NOGAL MATIZADO ANYPSA	UND	PROYECTOS	0	61.0169	0	19
1540	PRO00068	TUBO DE SILICONA SIKA COLOR TRANSPARENTE 300ML	UND	PROYECTOS	0	8.4746	0	19
1533	PRO00066	PAPELERA JUST HOME COLLECTION 30L	UND	PROYECTOS	0	97.3729	0	19
1532	PRO00065	PAPELERA DE PLÁSTICO REYPLAST PLATEADO 12L	UND	PROYECTOS	0	27.0339	0	19
1529	PRO00063	DISPENSADOR DE PAPEL TOALLA ROLLO AUTOCORTE  ELITE PROFESSIONAL	UND	PROYECTOS	0	183.5593	0	19
1526	PRO00060	IMPERMEABILIZANTE DE TECHOS Y TERRAZAS SIKAFILL TECHO-5 FIBRA GRIS 4L	UND	PROYECTOS	0	76.2712	0	19
1543	INF00065	AUDIFONOS MOTO BUDS, DE TABLET 000958 (ACTIVO N° 000965)	UND	INFORMÁTICA O IT	0	0	0	21
1544	MKT00070	MACETEROS BLANCOS (ACTIVO N° 000953)	UND	UTILES DE MARKETING	3	0	0	11
1542	INF00064	TABLET LENOVO IDEAD TAB PRO CON CAJA- CARGADOR ORIGINAL, 2 CABLES C-C Y USB-C, CASE PLOMO, LAPIZ TABLET Y MICROFONO CON BASE (ACTIVO N° 000958)	UND	INFORMÁTICA O IT	1	0	0	21
1548	ACT00021	BOTIQUIN DE MADERA (ACTIVO N° 000957)	UND	ACTIVOS	1	0	0	07
1549	SEG00008	PEDESTAL DE EXTINTOR ( N° 000961)	UND	SEGURIDAD INDUSTRIAL	1	0	0	16
1546	MKT00072	PALMERA DE 2 METROS (ACTIVO N° 000955)	UND	UTILES DE MARKETING	1	0	0	11
1545	MKT00071	PALMERA DE 2 METROS (ACTIVO N° 000954)	UND	UTILES DE MARKETING	1	0	0	11
1550	ACT00024	SOPORTE DE BASE PARA TABLET TRANYOO (ACTIVO N° 000959)	UND	ACTIVOS	1	0	0	07
1547	UTL00036	BASURERO+CEPILLO+RECOGEDOR DE MANO (ACTIVO N°000960)	UND	UTILES DE LIMPIEZA	0	0	0	13
\.


--
-- TOC entry 5228 (class 0 OID 17378)
-- Dependencies: 238
-- Data for Name: proyectos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.proyectos (id, nombre) FROM stdin;
1	PRUEBAPROYECTO
2	ALMACEN
3	900 GENERAL
4	901 SIERRA DORADA
5	902 PUERTO MADERO 1
6	903 PUERTO VALLARTA
7	905 ILLARY
8	904 PUERTO PALMERAS
9	906 HACIENDA ENSENADA
10	907 PUERTO MADERO  - CITY BEACH
11	908 PUERTO MADERO- SUMMER PARK
\.


--
-- TOC entry 5240 (class 0 OID 17576)
-- Dependencies: 250
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.refresh_tokens (id, usuario_id, token, expira_en, creado_en) FROM stdin;
326	4	n5l7iDTWEILfZY8OWBsLd946xJbbkSFHfirJEwX4eFqXZEVCiugfVPtQ4Y9H6eo1	2026-09-12 09:10:33.493	2026-09-05 09:10:33.493766
5	4	ioNImyubGVJsOqcJzISGblV57g7YFDRSPyJMvnDtLTwYcEw6k7yugKwEK2Ffcutt	2026-05-27 14:36:17.802	2026-05-20 14:36:17.803888
330	4	9rwnArmeIWKieCLXgXlq2PYrYcojgk1T87gZ4DI0F08FNfg3Cy8E5aceXWktiqHL	2026-09-14 17:48:24.596	2026-09-07 17:48:24.601255
331	4	QkE7kerwO8zB9WEsc1hKIHtAuyBcmn9RP3RLWyqR5d3bvdsxuYnokBwguK9q3Gxr	2026-09-15 15:23:05.757	2026-09-08 15:23:05.763435
9	4	ki9qQ9bxZRw4TUaQ4dzddDAFoQq9tkn0NROGrgzBiL6icMuCb4gKERs6SzznncHG	2026-05-28 10:39:58.185	2026-05-21 10:39:58.187199
400	4	fUgZmUp9GNNUaYm9fQYfDUIVxBh2PJ2F7PCl77PWyjEBGdoYNXJEP6NJfOZTjsxg	2026-10-16 17:56:14.044	2026-10-09 17:56:14.045072
11	1	2X1g2il1VNHrQJSfXC3Xejixk4zoCTXanhYpj3qMvRgLoesz3jUNfZltlta8E7cc	2026-05-28 13:02:49.816	2026-05-21 13:02:49.817953
190	4	KB35w1uDkXBVo7Dn0IVqvPmP9NHmn8iNtFPQSk3voKZ5nAPW82ctivjqKXlrRl4e	2026-07-16 16:26:10.054	2026-07-09 16:26:10.054678
13	4	pYHWvLiYviU1KNd6dcgedgPlVOCnQ0muwoLPwRX5ToSn6NDVnCRsoNUEaQ9iwRvo	2026-05-28 16:23:09.318	2026-05-21 16:23:09.31942
333	4	ZYq8nmkzmE7AOYJxRkIIyYeRFJ6vReyBYBwPujUMfpGBFfG7PNE4WvHT0m0oZRwJ	2026-09-15 15:57:31.138	2026-09-08 15:57:31.149041
334	4	e7UMaUP9WrNbsfPTFi0hnAlBKOIZ7sGGAevMqXk1ySQI04PaPkQGdzJxK4znJBUZ	2026-09-15 15:58:27.09	2026-09-08 15:58:27.10292
338	4	tY5udFH2tuWcL6r5BId57dvmolwrCPQXvXF3Kb3Rh3qWjsRHisZcLIPgFTwBUmjG	2026-09-15 18:02:57.863	2026-09-08 18:02:57.863519
20	4	6HF4NNkOKzyyYc9pgxxlv6j0ApwYzjkkX7WufDYhGyuO3nCezvpQDMi3aTzmTA7L	2026-05-29 16:12:41.357	2026-05-22 16:12:41.359816
77	4	A1F5OBHICKTdSj1vzhQm8x1SxAtwE3gkgW03FAMb1lgJovhxGGwmySLs7yfz4m4a	2026-06-19 11:27:19.805	2026-06-12 11:27:19.805916
134	4	pw3TQVci13aQ7pc9E98Dn74YftDu7KlkVn9mPsbtfWr8tDnE1BCAwMax0vqrp0GQ	2026-07-03 10:53:35.905	2026-06-26 10:53:35.90671
343	4	JTh7RNi5ErJzlKD4QifacEXwMy7agTUwYp53u72xYXfBSdUQ6TqzQXQ44VxrtLOw	2026-09-17 15:14:44.584	2026-09-10 15:14:44.585775
282	4	106kTp5DzBuWySUoR2bv76qiz91SFimxGw0MxZ948Z411v0CtcuptHFNHNdrkx4E	2026-08-24 17:55:18.08	2026-08-17 17:55:18.085681
29	1	yLp6DOLq0Bq4R5pbNkYXiyLajRUCl5mSrbMpFvSXMyS5VroNlsJrJ1GaeTt7vdTN	2026-06-01 16:22:23.68	2026-05-25 16:22:23.681241
86	4	y3HlVk0TdMg7StkqPvfp11OWWWkUGn4Z4G6LCWqQSrxl2jMvGiuAmDxZDZN7kEVY	2026-06-23 10:22:36.355	2026-06-16 10:22:36.356671
348	4	AIzwwBbyRgKCP5IZ9H9dU8AQBbEFP6OkKOkgoMwL6kmqzlCtbt4Ye6cAFHIEq3ZO	2026-09-18 17:05:57.486	2026-09-11 17:05:57.493864
144	4	nef6PtPfei6lO3tCayyIvaKd63pbIOjth87gcLGR8TlxWiXjWV1ZcYAwcA79ODLT	2026-07-07 18:06:04.206	2026-06-30 18:06:04.20715
416	4	EAWPJYePoH8altXZvRILdxHaEfzg013nV5ZDdtf5cwUPoVNovuJQgkCzvjZtGIGF	2026-10-24 12:54:31.997	2026-10-17 12:54:32.001405
149	4	BKBgn0MMTU82ez1RgBoTe9CCVYtsOD0Ow9hq06CR2tF6rPP51hqE4Vi3MpPUNVXj	2026-07-08 14:15:04.631	2026-07-01 14:15:04.633453
419	4	B0Phx11qZ7JicevhMT2xoS5dWkZHvDdXFnDmf1xpS29sbGOm88vyIsnZTa1WBx7K	2026-10-27 10:36:17.095	2026-10-20 10:36:17.097118
487	4	73sINeT5kPtS1W45Vt52cm6Afbz8MaCtn72GPzPJFRIfVsItiwJftjQV7mx5ojk7	2026-11-30 09:38:12.503	2026-11-23 09:38:12.504295
154	4	WJHU9RXEGJgs2AQMxykfBrG2jTp20Wm22QZCPY941Wdopm01L2YKSrsBsmHD1Iok	2026-07-09 14:29:48.405	2026-07-02 14:29:48.406132
218	4	nG6f3McCO4MF5Cx7A4hl0AiEa5NfSfgmfaHuaZAayJvVFcpchOjf4zzxRUq8nofu	2026-07-25 12:28:58.07	2026-07-18 12:28:58.07052
157	4	ME6v15DQR5VwB0CqTOjqlqFpbv8CjoPaah7HA5UfnkbmfSiPrLpDmH3zr8PxnILD	2026-07-09 16:23:13.484	2026-07-02 16:23:13.486181
300	4	D9S8uxBacuSuHBGs5s10Oc0Dbu4L6g2bzcvizkTJ8JGJz0f9DUBxkmn0YunDEo4v	2026-09-02 11:28:04.039	2026-08-26 11:28:04.039917
361	4	KFxAsu0d1vtIgY0gIbopt3q0d6GToj37uXwxciYXRt1ZebgOUlQq32Slxc53ixWM	2026-09-29 18:09:19.606	2026-09-22 18:09:19.607264
107	4	0nGBwnyVNP7iLWxMlcI6nrk0g3yjEuOd9XKTOsOqLFuBrrZEIorRecyZt76tLQeK	2026-06-25 15:26:11.718	2026-06-18 15:26:11.720954
162	1	pg5mxAUo7X9JtHblzd7n9iOBvLjSGSl6doWED4txpV7vCvvwdCHU1EptIVUx0r6p	2026-07-09 16:58:40.251	2026-07-02 16:58:40.252302
163	1	Ybfrq42dkTRXyyJnUdlSUf60VyryXq9byCUl9NT0vL72PK5pDTSWUO9iuVSSognv	2026-07-09 16:59:01.801	2026-07-02 16:59:01.802685
164	1	f4KSILrkeNEWCZ9IvRxsh2CECVed5Fj1crqoLPSebZ5oqJHBYgAD0aSovO1Bf7PC	2026-07-09 16:59:12.282	2026-07-02 16:59:12.283939
111	4	fEmn7qHsbxnOQacr6YtmFjqRJ9oaoBi5CDqoLiY4UF9Y8WnIMv3cgkiHqUAHAe2C	2026-06-26 10:14:39.252	2026-06-19 10:14:39.25431
165	4	jRPx17oUiTESP7UvrwNUz5ekAmWGoBNx6QWRVnGo5t5BaiVSnvcFBxN5K6cp4xSj	2026-07-09 18:10:55.354	2026-07-02 18:10:55.355079
114	4	vJbNkEq3lvsnj1g3mScymeovy9ORAkk9YVyOPdml1slMUYSSaiV8W1Uy3GzqF4JZ	2026-06-26 11:47:56.33	2026-06-19 11:47:56.330654
304	4	0WFhPH2Yw1BS9Dtt6iaVPSM8lKxMYP4IENspGLmb133NJr04e3VwJIeOK4VYHMHL	2026-09-02 15:38:01.419	2026-08-26 15:38:01.419541
170	4	TtjBUpQySWbXbqbRfHuUeZvM0cykZJ09nb1pouLXX8ZaCZuXeTxKJRknLe63POci	2026-07-10 15:36:54.13	2026-07-03 15:36:54.130982
427	4	lCq0KF3sbzzdYkc7DTs120i9gItA5E8bFIpH8XHdQ5vSoA73YD4NB2YuYW1pIATH	2026-11-02 10:15:31.559	2026-10-26 10:15:31.564869
308	4	hYdILFruialhlP187EZtb3q9UmsDwp4AAshyyW8r1nqWWyS2Ib03bbjePhdb9CYF	2026-09-03 15:01:25.455	2026-08-27 15:01:25.456192
175	4	oqy7xj6N9VaQsSTMJqClTwKo34zoKuYF1qPROWHhahzqdD5fCVmSvMnKqMcCtauD	2026-07-10 18:14:39.566	2026-07-03 18:14:39.574514
430	4	4X0M0iNyX7g6PRGlnAiFiNbOYRWOZ3VLkos52cRVYFDbvQ9XlbmpgauXhz08m3XU	2026-11-03 16:38:02.555	2026-10-27 16:38:02.556009
499	4	y3x4NIbFBiGVQIzx5cmskR8QoyY6Ob9UBLXPI8uEADp4VxpFTGpEa18OOMZvuktG	2026-12-03 12:19:52.454	2026-11-26 12:19:52.454816
235	4	aNkoJ4YyFprEtfLVdhFDv2S9St6DeigVK5xxyoTYFPpqoB22eQEAlCkhvEDaz5Xs	2026-07-29 17:41:58.242	2026-07-22 17:41:58.243087
316	4	YFAmdZy1tjBzajqu5NuxPU2rmkSugyaIl18qPgRTZ9FaMUer0lBKLuA8VXOvTKBA	2026-09-08 16:03:33.912	2026-09-01 16:03:33.917121
437	4	h7Z11OrGfPZHRruL9I0B5oB4z9MvYtEEjpc8BUtQBcRQLtmJhzIIaEh60jD7jPlw	2026-11-06 15:33:36.686	2026-10-30 15:33:36.687789
320	4	OLpJsk9TzlBgpnoPbE3EV1Vwo7AB0SY2Oie3c08knyEup3JAdufOocKvBcgcpvcD	2026-09-10 12:28:56.847	2026-09-03 12:28:56.847817
250	4	Tedr4F9Y9kODbUDoHyagCX8vaofSeio9Cz3anFiqcx1drjFOagPH2YiY2NjMPBPr	2026-08-10 18:00:02.802	2026-08-03 18:00:02.804977
386	4	HHhztgsaF3ycGxoQ8IwZIgFuZbwDasRuc9nucjQIbZBEQpyIPy6gyqZAWpGzxXsG	2026-10-10 11:56:23.594	2026-10-03 11:56:23.595328
252	4	gHgs4Ze9C8mtxjAF8yM9Cj5CThQ6PAGCGHpD6m7GoRf0xvulKlJRmJrFWNfq96Ki	2026-08-11 11:06:53.081	2026-08-04 11:06:53.08274
391	4	fGmMyTKIkrP6WUNHig5gwm5XHZVZlvY9SfxOLKy3aEGbGU3VfRbXeJTbmwqjwkxq	2026-10-12 18:02:39.684	2026-10-05 18:02:39.696042
394	4	0CBwD1MOlzDuzgc8GIWYTWYoHX93FDTzIqS2a1whqM21Y1nYZAU97BkIa48A5ahD	2026-10-13 15:24:58.99	2026-10-06 15:24:58.991325
461	1	bWxBiILdbiUVFsGULBcNQNwqKl8Yp0m8sp8DjyIPUGhDCirPsuUz4YCrTl0z42y2	2026-11-17 18:12:48.953	2026-11-10 18:12:48.968995
\.


--
-- TOC entry 5237 (class 0 OID 17541)
-- Dependencies: 247
-- Data for Name: rol_permisos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.rol_permisos (rol_id, permiso_id) FROM stdin;
1	1
1	2
1	3
1	4
1	5
1	6
1	7
1	8
1	9
1	10
1	11
1	12
1	13
1	14
1	15
1	16
1	17
1	18
1	19
1	20
1	21
1	22
1	23
1	24
1	25
1	26
4	1
4	2
4	3
4	4
4	5
4	6
4	7
4	8
4	9
4	10
4	11
4	12
4	13
4	14
4	15
4	16
4	17
3	15
3	1
3	14
3	10
3	2
3	6
2	15
2	1
2	14
2	11
2	12
2	10
2	3
2	4
2	2
2	7
2	8
2	9
2	6
\.


--
-- TOC entry 5234 (class 0 OID 17514)
-- Dependencies: 244
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, nombre, descripcion, es_sistema) FROM stdin;
1	SUPER_ADMIN	Acceso total al sistema	t
3	AUDITOR	Solo lectura en todos los módulos	f
4	JEFE_ALMACEN	Almacenero con capacidad de anular movimientos	f
2	ALMACENERO	Gestión de productos, movimientos y terceros	f
\.


--
-- TOC entry 5218 (class 0 OID 17276)
-- Dependencies: 228
-- Data for Name: terceros; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.terceros (id, tipo_tercero, documento_identidad, razon_social, direccion, telefono, email, tipo_documento_sunat) FROM stdin;
1	PROVEEDOR	00000000001	ARTESCO	AVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV	999999999	Artesco@5.com	6
2	PROVEEDOR	20608720171	A & C SOLUCIONES Y MULTISERVICIOS DURAND E.I.R.L.	MZA. K LOTE. 1 ASC. JOSE CARLOS MARIATEGUI AREQUIPA - AREQUIPA - CAYMA	959 723 565		6
3	PROVEEDOR	20453919499	A Y C IMPACTO PUBLICITARIO S.R.L.	AV. LIMA 407 URB. CERCADO DE YANAHUARA A MEDIA CDR. PLAZA YANAHUARA AREQUIPA		Exposuvivienda@gmail.com	6
4	PROVEEDOR	20100241022	ACEROS COMERCIALES S C R L	VIA.VARIANTE DE UCHUMAYO KM. 4 (FRENTE DE LADRILLERIAS DIAMANTE) AREQUIPA - AREQUIPA - CERRO COLORADO	054 451567		6
5	PROVEEDOR	20600511662	ACEROS MACIR E.I.R.L.	AV. PROGRESO NRO. 233 (A 4 CDRAS DEL PARQUE MAYTA CAPAC) AREQUIPA - AREQUIPA - MIRAFLORES			6
6	PROVEEDOR	10428796263	ACOSTA CALDAS MILCA	CAL. GONZALES PRADA NRO. 110 URB. MAGISTERIAL AREQUIPA AREQUIPA YANAHUARA			6
7	PROVEEDOR	20434824835	ACHAHUI - GARCIA - BOCCHIO ESTUDIO JURÍDICO S.A.C.	CAL.UGARTE NRO. 110 (FRENTE DE REGISTROS PUBLICOS) AREQUIPA - AREQUIPA - AREQUIPA		lando.achahuigutierrez@gmail.com	6
8	PROVEEDOR	20612036226	AELIM IMPORTACIONES S.A.C.	CAL.PIEROLA NRO. 541 C.H. NICOLAS DE PIEROLA ET.3 (2DO PISO) AREQUIPA - AREQUIPA - AREQUIPA			6
9	PROVEEDOR	20609560372	AGENCIA PUBLICITARIA ONE TO ONE E.I.R.L.	MZA. P LOTE. 08 URB. CERRO VERDE (UN COSTADO DEL ESTADIO DE CERRO VERDE) AREQUIPA - AREQUIPA - UCHUMAYO	974 211 505		6
10	PROVEEDOR	20608882091	AGREGADOS Y SERVICIOS MARIO ANDRE E.I.R.L.	MZA. E LOTE. 3 APV. UNION COSTANERA AREQUIPA - ISLAY - DEAN VALDIVIA			6
11	PROVEEDOR	10296298986	AGUILAR BERNEDO NESTOR ALEJANDRO	CAL. PIZARRO 412 INT 141 AREQUIPA - AREQUIPA - AREQUIPA			6
12	PROVEEDOR	10294533031	AGUILAR HUANCA FIORENTINO	CAL. PIZARRO 412 INT 120			6
13	PROVEEDOR	20612156876	AJ CATERING S.A.C.	CAL.QUESADA NRO. 112 URB. CERCADO DE YANAHUARA AREQUIPA - AREQUIPA - YANAHUARA	054 384200		6
14	PROVEEDOR	20600932684	ALEJANDRA DISTRIBUCIONES S.R.L.	AV. JORGE CHAVEZ NRO. 306 INT. A URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	993 768 647		6
15	PROVEEDOR	10418948090	ALEMAN CASTELO YURI IVETTE	CALLE BOLIVAR F-11 PUNTA DE BOMBON			6
16	PROVEEDOR	20612868086	ALPHA CONSULT INGENIERIA Y CONSTRUCCION S.A.C.	MZA. L LOTE. 11 P.J. JOHN F. KENNEDY MOQUEGUA - ILO - ILO			6
17	PROVEEDOR	10765516396	NINA MENDOZA YONMARCO LUIS	CALLE OCTAVIO MUÑOZ NAJAR 213			6
18	PROVEEDOR	10294849764	AMBROCIO PARICELA BENANCIO	CAL. AYACUCHO 304 CERCADO AREQUIPA - AREQUIPA			6
19	PROVEEDOR	20467534026	AMERICAN MOVIL PERU S.A.C.	AV. NICOLAS ARRIOLA 480 URB. SANTA CATALINA LA VICTORI LIMA -LIMA	511 613 1000		6
20	PROVEEDOR	10473791931	ANABEL JOY CONDORI INCAHUANACO	CALLE ALTO DE LA LUNA IN 105B	992870413		6
21	PROVEEDOR	10721537850	ANCONEIRA SANCHEZ DIONICIO	ZONA 4 COM 2 MZA. O LOTE. 1 ASC. CIUDAD DE DIOS AREQUIPA - AREQUIPA YURA	930 556 326		6
22	PROVEEDOR	10294403685	ANCORI AREVALO DANTE YONI	CAL. SENA NRO. 200 COO. 58 AREQUIPA AREQUIPA JOSE LUIS BUSTAMANTE Y RIVERO			6
23	PROVEEDOR	20600240049	ANGAL SERVICIOS INTEGRALES S.R.L.	MZA. C LOTE. 5 URB. BOULEVARD LAMBRAMANI AREQUIPA - AREQUIPA - AREQUIPA		exposuvivienda@gmail.com	6
24	PROVEEDOR	10476588079	ANGLES PEREZ JONATAN	MZA. C LOTE. 3 URB. QUISPICANCHIS CUSCO CUSCO CUSCO			6
25	PROVEEDOR	20558205033	ANTOJITOS DE AREQUIPA DULCE TRADICIÓN S.R.L.	AV. SALAVERRY NRO. 407 URB. VALLECITO AREQUIPA - AREQUIPA - AREQUIPA	982 770 409	info@antojitosdearequipa.com	6
26	PROVEEDOR	20600318056	AQP SAN FRANCISCO S.A.C.	CAL.SAN FRANCISCO NRO. 135 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	054 276035		6
27	PROVEEDOR	10405067850	ARELA DELGADO ROSA MARIA	URB. SAN JOSE UMACOLLO MZA. C LOTE. 8			6
28	PROVEEDOR	20601578671	ARQUEO - TOP SKULL S.A.C.	CAL.17 ABRIL MZA. G LOTE. 5 P.J. MARISCAL CASTILLA AREQUIPA - CERRO COLORADO			6
29	PROVEEDOR	20607623237	ARTDECO DECOCENTER PISOS LAMINADOS E.I.R.L.	AV. MARISCAL CÁCERES NRO. 100 (ESQUINA CON QUIROZ) AREQUIPA - AREQUIPA - AREQUIPA	912 780 199		6
30	PROVEEDOR	20602359191	ASESORIA E INTEGRACION TECNOLOGICA GROUP EMPRESA IND. DE RESP. LIMITADA - AITEC GROUP E.I.R.L.	AV. VICTOR ANDRES BELAUNDE MZA. B LOTE. 24 URB. PRIMAVERA AREQUIPA - AREQUIPA - YANAHUARA	989 811 577	zenaida@aitecperu.com	6
31	PROVEEDOR	10293441681	ASILLO MUNOZ VICTOR MARCELINO	PSJ. SANTA ROSA 182 AREQUIPA - AREQUIPA - AREQUIPA			6
32	PROVEEDOR	20454777621	ASOCIACION CIVIL DE INVESTIGACION PARA EL DESARROLLO Y LA EMPRESA - ACIDE	CAL.PAZ SOLDAN NRO. 815 (3 CDRAS ARRIBA DE AV. PROGRESO) AREQUIPA - AREQUIPA - MIRAFLORES		sgc@acideperu.org	6
33	PROVEEDOR	20194762195	ASPPROMAC DON MANUEL	CAL.VIRGEN DEL PILAR NRO. 70 (POR AV. JESUS NRO 100) AREQUIPA - AREQUIPA - AREQUIPA			6
34	PROVEEDOR	10771662540	AYALA HUAYTAPUMA MARILUZ	OTR. CERCADO, AV. VIRGEN DEL PILAR PUERTA 3, S/N C.C. DON MANUEL AREQUIPA		mariluzayala2@gemail.com	6
35	PROVEEDOR	10456137321	AYNA HUARAYA JORGE DAVID	A.H. A. BALUARTE MZA. 08 LOTE. 06 SAMEGUA - MARISCAL NIETO - MOQUEGUA			6
36	PROVEEDOR	20611496274	B & B INGENIO´S E.I.R.L.	CAL. CESAR VALLEJO 214 DPTO. 501 MIRAFLORES - AREQUIPA - AREQUIPA	912 163 366	gerencia.operaciones@bybingenios.com	6
37	PROVEEDOR	10426883100	BACA CJUIRO IRINEO	CAL. 2 DE MAYO  NRO.707			6
38	PROVEEDOR	10295655289	BARRIGA VALENCIA JUAN CARLOS	CAL. MANUEL AGUIRRE NRO. 203 URB. MAGISTERIAL AREQUIPA AREQUIPA AREQUIPA			6
39	PROVEEDOR	10430726892	BAZÁN FINAFLOR DANIEL ENRIQUE	BL. 5 A TORRES DE LA ALAMEDA DPTO. 304 MIRAFLORES - AREQUIPA - AREQUIPA			6
40	PROVEEDOR	10400050541	BECERRA ALANOCCA FLOR ANGELA	CAL. SANTA MARTA 101 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
41	PROVEEDOR	10434855832	BENAVENTE DELGADO JUNIOR EDUARDO	AV. INDEPENDENCIA 624 TDA 01 HEROES ANONIMOS AREQUIPA - AREQUIPA -AREQUIPA			6
42	PROVEEDOR	20613138677	BENITA CREATIVA S.A.C.	CAL.GENERAL MORAN NRO. 118 INT. 13 AREQUIPA - AREQUIPA - AREQUIPA	959 374 934		6
43	PROVEEDOR	10455207407	BERRIOS BARRIONUEVO LIZETH STEPHANIE	AV. JOSE QUIÑONES MZA. F LOTE10 URB. LOS CEDROS YANAHUARA - AREQUIPA - AREQUIPA	958 437 102	puppyhomeveterinaria@gmail.com	6
44	PROVEEDOR	20614287692	BESPOUK ENTERTAINMENT S.A.C.	CAL.ALFONSO UGARTE NRO. 216 INT. 5 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	990 271 111	raphael.llerena@gmail.com	6
45	PROVEEDOR	20601788676	BILL FINANCIAL SERVICES SOCIEDAD ANONIMA - BILL FINANCIAL SERVICES S.A.	AV. ALFREDO BENAVIDES NRO. 1944 URB. EL ROSEDAL (PISO 9) LIMA - LIMA - MIRAFLORES		www.billex.pe	6
46	PROVEEDOR	17196700315	BORDA CUELLAR HUGO SILVERIO	CAL. SAN CAMILO 320 - INT. A14 MERCADO SAN CAMILO (SEGUNDO PISO) AREQUIPA - AREQUIPA - AREQUIPA	968 410 798		6
47	PROVEEDOR	20609221691	BOULEVARD PIZARRO S.A.C.	PJ. PIZARRO 125 JOSE LUIS BUSTAMANTE Y RIVERO - AREQUIPA - AREQUIPA			6
48	PROVEEDOR	10418470891	BRAVO ESQUIVIAS GUSTAVO ROGER	CAL. ARTURO VILLEGAS NRO. 230 COO. N 14 AREQUIPA AREQUIPA MIRAFLORES			6
49	PROVEEDOR	20519147247	BUMERAN.COM PERU S.A.C	AV. ALMIRANTE MIGUEL GRAU NRO. 629 INT. 209 URB. SAN IGNACIO LIMA - LIMA - BARRANCO			6
50	PROVEEDOR	20611959410	BUSINESS MASTERMIND S.A.C.	CAL.PALACIO VIEJO NRO. 115 INT. 21 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
51	PROVEEDOR	10447551760	CABRERA QUISPE ELOY	AV. LIMA 300-MARIANO MELGAR -AREQUIPA-AREQUIPA			6
52	PROVEEDOR	10721293187	CACERES CCOLQUE JHONATAN PRUDENCIO				6
53	PROVEEDOR	10470727492	CACERES - PIEROLA BRUN ANDREA	CAL. HIPOLITO UNANUE NRO. 134 URB. LA  VICTORIA AREQUIPA AREQUIPA AREQUIPA			6
54	PROVEEDOR	10293457030	CACERES VARGAS SABINA FLORENTINA	CAL. ALTO DE LA LUNA 309 INT. 116 AREQUIPA - AREQUIPA - AREQUIPA			6
55	PROVEEDOR	10712005942	CACSIRE PONCE RUBEN ARTURO	CAL. GARCILAZO DE LA VEGA MZA. L LOTE. 16 P.J. ALTO JESUS AREQUIPA - AREQUIPA - PAUCARPATA			6
56	PROVEEDOR	10401728541	CAIRA MAMANI DE BERNAL OLGA MIRIAN	CAL. PIZARRO 201A ESQUINA CALLE SNTO DOMINGO CON PIZARRO			6
57	PROVEEDOR	10293590325	CALCINA AGUIRRE JULIA LUZMILA	MZA. C LOTE 1 P.J. SAN JOSE LA JOYA LA JOYA AREQUIPA - AREQUIPA	956 310 020		6
58	PROVEEDOR	10466755597	CALLO PARILLO DANIEL ALVARO	CAL. COLON NRO. 401 AREQUIPA ISLAY PUNTA DE BOMBON	917 233 413		6
59	PROVEEDOR	20124994340	CAMARA DE COMERCIO E INDUSTRIA AREQUIPA	CAL. QUEZADA NRO. 104 RES. YANAHUARA YANAHUARA - AREQUIPA - AREQUIPA	(054) - 380505		6
60	PROVEEDOR	10108169252	CAMPOS FRANCO EDITH MARLENY	AV. JOSE FAUSTINO SANCHEZ CAR NRO. 615 URB. SAN FELIPE LIMA LIMA JESUS MARIA			6
61	PROVEEDOR	10296514328	CANAHUA HUAMAN DIONICIO	AV. JOSE FAUSTINO SANCHEZ CAR NRO. 615 URB. SAN FELIPE LIMA - LIMA - JESUS MARIA			6
62	PROVEEDOR	10424789840	CANAZA PARI JORGE LUIS	CAL. PIEROLA NRO 574 CERCADO - AREQUIPA	995 654 151	jorgecanaza972@gmail.com	6
63	PROVEEDOR	10400061951	CARI MAMANI ELISEO	CAL. MIGUEL GRAU S/N AREQUIPA AREQUIPA SOCABAYA	959 562 833		6
64	PROVEEDOR	10295640192	CARPIO RODRIGUEZ ROSMERY YRACEMA	CARRETERA PANAMERICANA SAN JOSE C-3 LA JOYA AREQUIPA	959 522 517		6
65	PROVEEDOR	20456244719	CASA RAMS S.R.L.	CAL.RICARDO PALMA MZA. H LOTE. 11 URB. MAGISTERIAL 2 (1CDRA ABAJO DEL ESTADO UMACOLLO-TDA 2) AREQUIPA - AREQUIPA - AREQUIPA			6
66	PROVEEDOR	10473036130	CASQUINA QUIRITA GEYOMINA LUZMA	CAL. VIRGENDEL PILAR 70 OTR C.C. ASPROMAC DON MANUEL AREQUIPA	916 764 549		6
67	PROVEEDOR	10410859365	CASTILLO ESPINOZA JOHNNY HONORIO	PZA. UMACHIRI 407 AREQUIPA MARIANO MELGAR		johnnycaes@gmail.com	6
68	PROVEEDOR	10447350098	CASTILLO MALLMA DANIEL	CAL. GUIRRE NRO 110 AREQUIPA-AREQUIPA-MIRAFLORES			6
69	PROVEEDOR	20608310909	CAYEY EC E.I.R.L	MZA. O5 LOTE. 2 VLL. VILLA MOQUEGUA MOQUEGUA - MARISCAL NIETO - MOQUEGUA			6
71	PROVEEDOR	10430764174	CONDORI CONDORI CLAUDIA PATRICIA	AV. JESUS NRO. 298 INT.202 CC LAS MALVINAS-AREQUIPA			6
72	PROVEEDOR	20558137950	CONSORCIO COMERCIAL RECORD S.R.L.	CAL.DEAN VALDIVIA NRO. 320 (DEL PARQUE DUAMEL A 1/2 CDRA) AREQUIPA - AREQUIPA - AREQUIPA			6
73	PROVEEDOR	10442189159	CCOPA MOLINA EDITH MONICA	MZA. D LOTE. 14 ASC. VILLA MINERIA CHEN CHEN MOQUEGUA MARISCAL\r\nNIETO MOQUEGUA			6
74	PROVEEDOR	10429264613	CCOSCCO TURPO MARIA DEL CARMEN	CALL SAN CAMILO TDA. 15 C C LA PLAZALOTE AREQUIPA - AREQUIPA - AREQUIPA	960 319 100		6
70	PROVEEDOR	20498680730	CENTRO DE MATIZADOS FULL COLORS E.I.R.L.	AV. MARISCAL CASTILLA NRO. 637 INT. TD.5 AREQUIPA - AREQUIPA - MIRAFLORES			6
76	PROVEEDOR	20558284073	CENTRO PAPELERO Y UTILES SAN ROMAN S.A.C.	AV. OLIMPICA NRO. 410 URB. IV CENTENARIO (AL FRENTE DE GRIFO PECSA) AREQUIPA - AREQUIPA - AREQUIPA			6
77	PROVEEDOR	20612274445	CEPAKOI S.A.C	PJ. PIZARRO 125 JOSE LUIS BUSTAMANTE Y RIVERO - AREQUIPA - AREQUIPA			6
78	PROVEEDOR	10421002873	CHACHICO CARBAJAL LIZBETH	CAL. DEAN VALDIVIA NRO. 109 AREQUIPA - AREQUIPA	953 760 778		6
79	PROVEEDOR	10401912369	CHAMBI MAMANI LUIS ANGEL	CAL. SAN JOSE 322B, AREQUIPA - AREQUIPA - AREQUIPA	941 185 341		6
80	PROVEEDOR	10716180081	CHAMBI MENDOZA EDGAR EDUARDO	PJ. HUASCAR, ZN A MZA. N LOTE. 6 P.J. AUGUSTO FREYRE GARCIA AREQUIPA - AREQUIPA - JACOBO HUNTER			6
81	PROVEEDOR	20558285550	CHAQCHAO ORGANIC CHOCOLATES E.I.R.L. - CHAQCHAO CHOCOLATES E.I.R.L.	CAL.SANTA CATALINA NRO. 204 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	958 086 581		6
82	PROVEEDOR	10044292021	CHAVEZ CONDORI ANYELARD ADUARDO	CAL. FRANCISCO BOLOGNESI N° 209 MOQUEGUA MARISCAL NIETO	998 745 832		6
83	PROVEEDOR	10442350596	CHIRINOS CONDORCHOA WILMAN OLGER	ASC. CASA HUERTA GRAN SAN MIGUEL ZONA A MZA. G LOTE 1 MARIANO MELGAR - AREQUIPA - AREQUIPA	963 781 183		6
84	PROVEEDOR	20456127917	CHOPERS DISTRIBUCIONES E.I.R.L.	CAL.SANTO DOMINGO NRO. 400B URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	054 231635	ventascorporativas@libreriaordoñez.com	6
85	PROVEEDOR	10470869611	CHOQUE YANCAPALLO ADRIAN FAUSTINO	CALLE 21 S/N URB. VISTA ALEGRE ORCOPAMPA-CASTILLA-AREQUIPA	975 087 471		6
86	PROVEEDOR	10427584980	CHOQUETOCRO CHARCA LUZ MARIA	AV. LOS INCAS MZA. B LOTE 3 P.J. 9 DE DICIEMBRE AREQUIPA, AREQUIPA, MARIANO MELGAR			6
87	PROVEEDOR	20606572922	CLINICA GALENO MOQUEGUA S.A.C.	A.V. SELVA ALEGRE MZA. B' LOTE. 01 MOQUEGUA - MARISCAL NIETO - MOQUEGUA	953 969 695		6
88	PROVEEDOR	20455005273	CLINICA VETERINARIA SAN LUIS E.I.R.L.	MZA. E LOTE. 18 URB. VALENCIA AREQUIPA - AREQUIPA - YANAHUARA	054 272 244	vesanluisaqp@hotmail.com	6
89	PROVEEDOR	10093020338	COAGUILA MIRANDA ROCIO DEL PILAR	CAL. SANTA CATALINA Y CALLE VI 100 AREQUIPA - AREQUIPA - AREQUIPA	959577997		6
90	PROVEEDOR	10718641956	COAGUILA SALGADO EMERSON JOEL	MZA. D LOTE. 13 RES. EL DORADO AREQUIPA - AREQUIPA - SACHACA	958 166 560		6
91	PROVEEDOR	20127765279	COESTI S.A.	AV. CIRC. GOLF. LOS INCAS 134 TORRE 1 PISO 18 SURCO LIMA-LIMA			6
92	PROVEEDOR	20610337148	COLEGIO DE ARQUITECTOS DEL PERU REGIONAL MOQUEGUA	AGR. M. L .URQUIETA MZA. D6 LOTE. 5 FONAVI I ETAPA, ALTURA CALLE CALLAO MOQUEGUA - MARISCAL NIETO - MOQUEGUA			6
93	PROVEEDOR	20279827946	COLEGIO DE ARQUITECTOS DEL PERU REGIONAL TACNA	NRO. MZ-A INT. LT07 URB. AURORA (MAS ARRIBA DEL COLEGIO F.A.Z.) TACNA - TACNA - TACNA	52 424179		6
94	PROVEEDOR	20172652299	COLEGIO DE ARQUITECTOS DEL PERU-REGIONAL AREQUIPA	CAL.BOLIVAR NRO. 207 AREQUIPA - AREQUIPA - AREQUIPA	054 227058		6
95	PROVEEDOR	20172977911	COLEGIO DE ARQUITECTOS DEL PERU-REGIONAL LIMA	AV. SAN FELIPE NRO. 999 LIMA - LIMA - JESUS MARIA	01 4724896		6
535	TRABAJADOR	73112881	MENDEZ FLORES OMAR GABRIEL				1
96	PROVEEDOR	20311930525	COMERCIAL FERRELUZ E.I.R.L.	CAL.PIEROLA NRO. 555 AREQUIPA - AREQUIPA - AREQUIPA			6
97	PROVEEDOR	20434898529	COMERCIAL D&V E.I.R.L.	CAL.LA MERCED NRO. 500 (ESQUINA CON 28 DE JULIO) AREQUIPA - AREQUIPA - AREQUIPA	054 211615	comercialdv@gmail.com	6
98	PROVEEDOR	20455718237	COMERCIAL INDUSTRIAL CHAYÑA S.R.L.	MLC.CHORRILLOS NRO. 101H AREQUIPA - AREQUIPA - MIRAFLORES	054 578 894		6
99	PROVEEDOR	2040630872	COMERCIAL GUIDO SOCIEDAD COMERCIAL DE RESPONSABILIDAD LIMITADA	AV. MARISCAL RAMON CASTILLA NRO. 400 INT. 27 URB. LA NEGRITA AREQUIPA - AREQUIPA - AREQUIPA			6
100	PROVEEDOR	20456233431	COMERCIAL MADERERA & FERRETERIA HNOS MENDOZA S.A.C.	CAL.AURELIO DE LA FUENTE 327- NRO. 329 AREQUIPA - ISLAY - MOLLENDO		comercialmaderedamendoza@gmail.com	6
101	PROVEEDOR	10405408690	COMERCIAL ORION	CALLE PIZARRO N°417 TIENDA N°103 AREQUIPA-AREQUIPA			6
102	PROVEEDOR	20455461287	COMERCIAL PASAMANERIA OCON S.A.C.	AV. SIGLO XX NRO. 140 AREQUIPA - AREQUIPA - AREQUIPA		fenix21.13@gmail.com	6
103	PROVEEDOR	20455008884	COMERCIAL PIRAMIDE S.R.L.	AV. QUIROZ NRO. 125 URB. MARIA ISABEL AREQUIPA - AREQUIPA - AREQUIPA	054 201 418	comercialpirmidesrl1@gmail.com	6
104	PROVEEDOR	20454425783	COMEXA S.R.L	CAL.PIZARRO NRO. 120A AREQUIPA - AREQUIPA - AREQUIPA			6
105	PROVEEDOR	20608300393	COMPAÑIA FOOD RETAIL S.A.C.	CAL.CESAR MORELLI NRO. 181 URB. SAN BORJA NORTE (PISO 3) LIMA - LIMA - SAN BORJA			6
106	PROVEEDOR	20610693432	COMPUTOTAL E.I.R.L.	CAL.OCTAVIO MUÑOZ NAJAR NRO. 223 INT. 126 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	961 421 027	computotal11@gmail.com	6
107	PROVEEDOR	20600421990	COMPUTRABAJO PERÚ S.A.C.	AV. VICTOR ANDRES BELAUNDE, EDIFICIO REAL UNO NRO. 147 DPTO. 1201 INT. 1202 (VIA PRINCIPAL 123) LIMA - LIMA - SAN ISIDRO	(511) 743-6600	facturacion-pe@computrabajo.com	6
108	PROVEEDOR	10449408093	CON GALLEGOS PEDRO PERCY	ASC. CORAZON DE JESUS MZA. H LOTE. 5 CHIGUATA - AREQUIPA - AREQUIPA	969 109 509		6
109	PROVEEDOR	20141189850	CONECTA RETAIL S.A.	AV. LUIS GONZALES NRO. 1315 URB. CERCADO DE CHICLAYO LAMBAYEQUE - CHICLAYO - CHICLAYO	(01) 2002870	https://www.lacuracao.pe/	6
110	PROVEEDOR	20606909871	CONFECCIONES HUMBSER EIRL	CALLE ALIPIO PONCE 106 URB. GUARDIA CIVIL	054-313324	ventas@humbserwear.com	6
111	PROVEEDOR	20607800422	CONFECCIONES ROSSY COLLECTION SAC	JR. MARISCAL AGUSTIN GAMARRA NRO. 654 DPTO. 327 INT. 3 URB. EL PORVENIR (TERCER PISO GALERIA GUISADO LA VICTORIA) LIMA - LIMA - LA VICTORIA	989 720 491		6
112	PROVEEDOR	20498566015	CONFECCIONES RUTSBEL S.A.C.	CAL.PERU NRO 326 TIENDA 220, AREQUIPA - AREQUIPA - AREQUIPA	996 206 287	rutsbelsac@hotmail.com	6
113	PROVEEDOR	10431742069	CONSA HUAYTAPUMA AGUSTIN	AV. VIRGEN DEL PILAR S/N INTERIOR 514 C.C. DON MANUEL AREQUIPA - AREQUIPA	959 500 717	az132agustin@hotmail.com	6
114	PROVEEDOR	20605880402	CORPORACION LEON IMPRESOR SOCIEDAD COMERCIAL DE RESPONSABILIDAD LIMITADA	AV. GOYENECHE MZA. B1 LOTE. 02 PT MIRAFLORES AREQUIPA - AREQUIPA - MIRAFLORES	953 849 290	arnaldovetancur@hotmail.com	6
115	PROVEEDOR	20613136267	CORPORACION LEXCOR S.A.C.	AV. GARCILAZO DE LA VEGA NRO. 1251 INT. 174 (CENTRO COMERCIAL COMPUPLAZA) LIMA - LIMA - LIMA	963 972 058		6
116	PROVEEDOR	2050642178	CORPORACIÓN RICO S.A.C.	CAR.PANAMERICANA SUR MZA. B LOTE. 12 Z.I. ASOC. AGRICOLA CONCORDIA (PANAMERICANA SUR KM 17.2) LIMA - LIMA - VILLA EL SALVADOR			6
117	PROVEEDOR	20612166952	CORPORACION SUMAC RUNA SAC.	CALLE SAN JOSE 213 B AREQUIPA - AREQUIPA - AREQUIPA			6
118	PROVEEDOR	20600221826	CREDIADORVA EIRL.	CAL. CHILE 106URB. LANIFICIO JOSE LUIS ByR AREQUIPA			6
119	PROVEEDOR	10740435995	CRUZ ARCE BRYAN STEVE	CALLE LA RECOLETA 134 URB LA RECOLETA AREQUIPA - AREQUIPA		bryansca333@gmail.com	6
120	PROVEEDOR	20455615187	D.L. CASAS IMPRESIONES E.I.R.L.	CAL.PIZARRO NRO. 306 INT. 107 AREQUIPA - AREQUIPA - AREQUIPA			6
121	PROVEEDOR	20610852395	DATA STRATEGY S.A.C.	MZA. B LOTE. 3 URB. ALVAREZ THOMAS (PARALELA DEL COLEGIO FLEMING) AREQUIPA - AREQUIPA - AREQUIPA	998 183 051	plataformacomercial@diarioep.pe	6
122	PROVEEDOR	10409185393	DEL CARPIO RIVERA YESSENIA YANIRA	CAL. SANTO DOMINGO 220			6
123	PROVEEDOR	10296288638	DELGADO VALDIVIA ROBERTO CARLOS	CALLE COMERCIO NERCIO 424- ISLAY - MOLLENDO AREQUIPA - ISLAY - MOLLENDO	934 879 884		6
124	PROVEEDOR	20510069251	DH EMPRESAS PERU S.A.	AV. MANUEL OLGUIN NRO. 211 INT. 504 LIMA - LIMA - SANTIAGO DE SURCO			6
125	PROVEEDOR	10435814358	DIAZ DIAZ MILTON CESAR	CAL. LAS RETAMAS MZA. LL LOTE. 06 URB. PANDO ARAMBURU LIMA - LIMA - SAN MIGUEL			6
126	PROVEEDOR	20608898183	DIRECT SERVICES S.A.C.	CAL.JERUSALEN NRO. 304 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
127	PROVEEDOR	20611241021	DISEÑO Y CONFECCIONES FINESSE COAT E.I.R.L.	AV. LIMA NRO. 574 URB. VALLECITO AREQUIPA - AREQUIPA - AREQUIPA			6
128	PROVEEDOR	20612785148	DISTRIBUCIONES GLOBAL SUR E.I.R.L.	CAL.ALTO DE LA LUNA NRO. 312 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	951 943 333		6
129	PROVEEDOR	20611525568	DISTRIBUCIONES Y MULTISERVICIOS COROPUNA EIRL.	AV. CIRCUNVALACION ZONA D MZA. 52 LOTE. 9-D1 URB. SEMIRURAL PACHACUTEC  CERRO COLORADO - AREQUIPA			6
130	PROVEEDOR	20612118044	DISTRIBUIDOR FERRETERO ROLDEM PERU S.A.C.	CAL.ALTO DE LA LUNA NRO. 338 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	991 142 300		6
131	PROVEEDOR	20606737549	DISTRIBUIDORA EXFE S.A.C.	CAL.ALTO DE LA LUNA NRO. 302B URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
132	PROVEEDOR	20455938351	DISTRIBUIDORA FERRETERA FERSUR E.I.R.L.	AV. VIRGEN DEL PILAR NRO. S/N (C.C. DON MANUEL PUERTA 1 SECTOR 1 TDA. 6) AREQUIPA - AREQUIPA - AREQUIPA			6
133	PROVEEDOR	2049810083	DISTRIBUIDORA FERRETERA MARICEL E.I.R.L.	CAL.VIRGEN DEL PILAR NRO. 101 (SQ AV JESUS 100 FRENTE OV M CASTILLA) AREQUIPA - AREQUIPA - AREQUIPA			6
134	PROVEEDOR	2060225026	DISTRIBUIDORA NAGAVE E.I.R.L.	CAL.SAN CAMILO NRO. 200 URB. CERCADO (1ER PISO AL FRENTE DE CAJA AREQUIPA) AREQUIPA - AREQUIPA - AREQUIPA			6
135	PROVEEDOR	20611189983	DISTRIBUIDORA VITANYA EIRL.	CAL. SUCRE MZA. I1 LOTE 5 AREQUIPA ISLAY PUNTA DE BOMBOM	959 422 998	yulianapatricialopezcondori@gmail.com	6
136	PROVEEDOR	20610543716	DISTRIBUIDORA & COMERCIALIZADORA Y.J. EN SEGURIDAD INDUSTRIAL E.I.R.L.	AV. VIRGEN DEL PILAR NRO. 70 INT. C5 OTR. CENTRO COMERCIAL DON MANUEL (INGRESO PASADISO PRINCIPAL) AREQUIPA - AREQUIPA - AREQUIPA			6
137	PROVEEDOR	20545916674	DISTRIBUIDORA YVANA SOCIEDAD ANONIMA CERRADA	PRLG. PARINACOCHAS NRO. 1002 (CRUCE ISABEL LA CATOLICA CON PARINACOCHA) LIMA - LIMA - LA VICTORIA	054 626420	yvanaaqp@gmail.com	6
138	PROVEEDOR	20604874212	DON PECHUGA S.A.C.	MZA. C LOTE. 4 URB. RESIDENCIAL SAN PEDRO (FRENTE A PROMART) AREQUIPA - AREQUIPA - YANAHUARA		donpechuga@gmail.com	6
139	PROVEEDOR	20609755734	DRYMAC PERU E.I.R.L.	AV. LIMA NRO. 134 URB. CERCADO DE MARIANO MELGAR AREQUIPA - AREQUIPA - MARIANO MELGAR			6
140	PROVEEDOR	20605499385	DRYWALL SUR EDIFICACIONES GENERALES S.A.C.	AV. MARISCAL CASTILLA 900-A MZA. C' LOTE. 22 URB. MARIANO MELGAR AREQUIPA - AREQUIPA - MARIANO MELGAR	942 434 747	www.drywallsuredificacionesgenerales.com	6
141	PROVEEDOR	20539415248	DSERVICIOS TURISTICOS GENERALES S.R.L.	CAL.BALLON FARFAN NRO. 128 URB. LA QUINTA (COSTADO RESTAURANTE MARES) AREQUIPA - AREQUIPA - AREQUIPA			6
142	PROVEEDOR	10295679901	EDITH RODRIGUEZ VELASQUEZ	AV. ALCIDES CARRION MZ. C C.C. EL ALTIPLANO - JOSE LUIS ByR AREQUIPA	953 767 200		6
143	PROVEEDOR	20119205949	ELECTRO SUR MOQUEGUA SA.	CALLE ZELA N°408CERCADO TACNA - TACNA - TACNA			6
144	PROVEEDOR	20496514140	ELECTRONICA GONZALES EIRL.	CALLE PIZARRO 316 - 335 AREQUIPA - AREQUIPA			6
145	PROVEEDOR	20608740393	ELECTRONICA YAN E.I.R.L.	CAL.PIZARRO NRO. 328 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	969 224 154		6
146	PROVEEDOR	20455151768	EMILY E.I.R.L.	CAL.DEAN VALDIVIA NRO. 304 INT. 1 AREQUIPA - AREQUIPA - AREQUIPA			6
147	PROVEEDOR	20603276826	EMPLEOPOLIS PERU SOCIEDAD ANONIMA CERRADA - EMPLEOPOLIS PERU S.A.C.	AV. PASEO DE LA REPUBLICA NRO. 3195 INT. 1004 URB. SANTA ANA LIMA - LIMA - SAN ISIDRO	998 067 781	facturacionelectronica@empleopolis.pe	6
148	PROVEEDOR	20273009958	EMPRESA COMERCIAL Y SERVICIOS ANDREA SCRL	MZA. I LOTE. 9 URB. MIRAMAR (A DOS CUADRAS DE SEDAPAR) AREQUIPA - ISLAY - MOLLENDO			6
149	PROVEEDOR	20532416541	EMPRESA CONSTRUCTORA ACHACALA EIRL	CAL.SAN CRISTOBAL MZA. E LOTE. 09 P.J. MARISCAL NIETO (ESPALDAS DEL COLEGIO MARISCAL NIETO) MOQUEGUA - MARISCAL NIETO - MOQUEGUA			6
150	PROVEEDOR	20449370695	EMPRESA DE TRANSPORTES Y SERVICIOS PACIFICO SUR EXPRESS S.A.C	CAL.JUNIN NRO. 1068 (ALTURA DE LA IGLESIA BELEN) MOQUEGUA - MARISCAL NIETO - MOQUEGUA			6
151	PROVEEDOR	10461993368	ENCINAS YANARICO CINDY JANINA	CALLE SANTA MARTA 314 - A CERCADO ARREQUIPA			6
152	PROVEEDOR	20106897914	ENTEL PERU S.A.	AV. REPUBLICA DE COLOMBIA NRO. 791 (PISO 14 ESQ. CDRA 34 PASEO D L REPUBLICA) LIMA - LIMA - SAN ISIDRO	123		6
153	PROVEEDOR	20115776283	EPS MOQUEGUA S.A.	CAL.ILO NRO. 653 P.J. EL SIGLO MOQUEGUA - MARISCAL NIETO - MOQUEGUA	053-463838		6
154	PROVEEDOR	20265681299	EQUIFAX PERU S.A.	CAL. CHINCHON 1018 PISO 13 SAN ISIDRO LIMA - LIMA	01 415 0300		6
156	PROVEEDOR	20454688440	ESCEN S.A.C.	AV. AREQUIPA NRO. S/N URB. SELVA ALEGRE (CUADRA 1 FRENTE A CENTRO MUSICAL AREQUIP) AREQUIPA - AREQUIPA - ALTO SELVA ALEGRE			6
157	PROVEEDOR	10718863886	ESTEBAN CASTRO JAIRO ALDAIR ROBERTO	-			6
158	PROVEEDOR	20100199158	ESTILOS S.R.L.	AV. NICOLAS AYLLON NRO. 2925 LIMA - LIMA - EL AGUSTINO			6
159	PROVEEDOR	20608490711	ESTRUCTURAS METALICAS MANRIQUE E.I.R.L.	AV. REPUBLICA NRO. 304 URB. CERCADO DE MARIANO MELGAR AREQUIPA - AREQUIPA - MARIANO MELGAR			6
160	PROVEEDOR	20549566490	ETERNIASOFT S.A.C.	AV. SAN BORJA SUR NRO. 754 - LIMA LIMA SAN BORJA LIMA-LIMA-SAN BORJA			6
161	PROVEEDOR	20100211115	FAB DE CHOCOLATES LA IBERICA SA.	CAL. LOS MERCADERES 102-URB CERCADO - AREQUIPA - AREQUIPA		chocolates@laiberica.com.pe	6
162	PROVEEDOR	20600364899	FABRICA DE MALLAS RECORD E.I.R.L.	MLC.SOLEZZI NRO. 108 (A 1/2 CDRA DEL OVALO MARISCAL CASTILLA) AREQUIPA - AREQUIPA - MARIANO MELGAR		hector.todoenmallas@gmail.com	6
163	PROVEEDOR	20498509305	FABRICA E INGENIERIA DE ESTRUCTURAS METALICAS DEL SUR S.R.L.	AV. MARISCAL CASTILLA N° 607, MIRAFLORES - AREQUIPA - AREQUIPA	406805		6
164	PROVEEDOR	20100108616	FASHION RETAIL SOCIEDAD ANONIMA	AV. LOS FAISANES NRO. 420 URB. LA CAMPIÑA (CRUC. LOS FAISANES Y JR TENIENTE JIMENEZ) LIMA - LIMA - CHORRILLOS			6
165	PROVEEDOR	20604018987	FERIA INTERNACIONAL DEL LIBRO AREQUIPA	COO. C. ABOGADOS MZA. D LOTE. 1 YANAHUARA - AREQUIPA - AREQUIPA			6
166	PROVEEDOR	20454118180	FERROSISTEMAS S.R.L.	AV. QUIROZ NRO. 125C URB. MARIA ISABEL (ESQUINA CON CALLE JUNIN 110) AREQUIPA - AREQUIPA - AREQUIPA	944 944 261		6
167	PROVEEDOR	20303368877	FIGTUR S.A.	AV. GUARDIA CIVIL NRO. 727 URB. CORPAC LIMA - LIMA - SAN BORJA			6
168	PROVEEDOR	10461193027	FLORES SAIRA ORIELY DEL PILAR	CAL. GONZALES PRADA NRO. 110 URB. MAGISTERIAL AREQUIPA AREQUIPA YANAHUARA			6
169	PROVEEDOR	10295950574	FLORES CHULLO FELIPE	AV. JESUS NRO. 100 INT. J778 C.C. ASPPROMAC DON PAUCARPATA - AREQUIPA - AREQUIPA			6
170	PROVEEDOR	20611666200	FLOW TOGOPA E.I.R.L.	CAL.CALLAO NRO. 102 URB. SAN MARTIN DE SOCABAYA AREQUIPA - AREQUIPA - SOCABAYA	974 198 033		6
171	PROVEEDOR	10451947694	FRANCO ROSALES CARLOS ALBERTO	CALLE AYACUCHO NRO. 117 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
172	PROVEEDOR	10218575191	FUENTES CHANCA LUIS ANTONIO	AVIS 14 DE SETIEMBRE MZ. C LT. 1			6
173	PROVEEDOR	20614191512	FULLPOWER SAFETY E.I.R.L.	AV. VIRGEN DEL PILAR NRO. S/N INT. H1 (C.C. ASPROMAC DON MANUEL) AREQUIPA - AREQUIPA - AREQUIPA	947 223 850	Powerplus.eirl@gmail.com	6
174	PROVEEDOR	20610551344	FUNDISOL & REPUESTOS E.I.R.L.	AV. JESUS NRO. 221 URB. CERCADO DE MARIANO MELGAR (FRENTE A LAS MALVINAS) AREQUIPA - AREQUIPA - AREQUIPA			6
175	PROVEEDOR	20603492898	FUNDO SIERRALTA S.A.C	CAL.CATALUÑA MZA. 9 LOTE. U3 URB. LA CAPILLA LIMA - LIMA - LA MOLINA			6
176	PROVEEDOR	20611787872	G Y G SAFETY S.A.C.	AV. JESUS NRO. 100 INT. 1 URB. CERCADO DE MARIANO MELGAR AREQUIPA - AREQUIPA - AREQUIPA	965 141 064	gygsafetyventas12@hotmail.com	6
177	PROVEEDOR	20611739975	GADIEL CONTRATISTAS E.I.R.L.	MZA. L LOTE. 09 ASC. SIGLO 21 MOQUEGUA - MARISCAL NIETO - SAN ANTONIO			6
178	PROVEEDOR	10488837503	GALDOS VILLEGAS SUSAM	AV. JESUS 221E MZA C LOTE 6 MARIANO MELGAR - AREQUIPA - AREQUIPA	965 141 064		6
179	PROVEEDOR	10414283824	GALLEGOS MAMANI YINA		995 241 660		6
180	PROVEEDOR	10464334918	GALLEGOS ROJAS CLAUDETTE YADIRA	CAL. TUPAC AMARU NRO. 104 URB. LA LIBERTAD AREQUIPA - CERRO COLORADO			6
181	PROVEEDOR	10734832915	GOICOCHEA GOICOCHEA EDUAR	CAL. PIZARRO 214-A CERCADO - AREQUIPA	975 059 173	inversionesgoicocheaaqp@gmail.com	6
182	PROVEEDOR	20606968575	GOLD SPORT S.R.L.	CAL.DEAN VALDIVIA NRO. 321 INT. 101 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
183	PROVEEDOR	10305041012	GOMEZ CENTENO BACILIA	A. V. SAN DIEGO MZA. G LOTE. 02 5 CDRAS DEL INSTITUTO PEDAGOGICO MOQUEGUA - MARISCAL NIETO - MOQUEGUA			6
184	PROVEEDOR	10411278218	GONZALES SALAS MARIO CESAR	CAL. ALFONSO UGARTE NRO. 207 AREQUIPA AREQUIPA MARIANO MELGAR			6
185	PROVEEDOR	20608515594	GRECIA 200 CONSTRUCTORA SAC.	CAL. RIVERO 306 CERCADO AREQUIPA-AREQUIPA			6
186	PROVEEDOR	2061529251	GRESUR S.R.L.	AV. LOS INCAS MZA. J LOTE. 1 URB. PABLO VI AREQUIPA - AREQUIPA - AREQUIPA		alain.94.ahq@gmail.com	6
536	TRABAJADOR	72364765	Bryan Neyra Nina		956959100	sistemas@palmadelrioinmobiliaria.org	1
187	PROVEEDOR	20328635667	GRIFO ALTO DE AMADOS S.R.L.	AV. SANCHEZ TRUJILLO NRO. S/N INT. S/N P.T. ALTO DE AMADOS (GRIFO ALTO DE AMDOS) AREQUIPA - AREQUIPA - SACHACA	054 440715		6
188	PROVEEDOR	20100075858	GRIFO SAN IGNACIO SAC.	AV. SATA CECILIA N° 575 URB. LOS SAUCES LIMA - LIMA - ATE			6
189	PROVEEDOR	20601809975	GLOBAL AUDIO & MICROELECTRONICA E.I.R.L.	CAL.PIZARRO NRO. 333 URB. CERCADO (GALERIA EPICENTER) AREQUIPA - AREQUIPA - AREQUIPA			6
190	PROVEEDOR	20613842587	GRUPO BOHR SERVICIOS ELÉCTRICOS, ELECTRÓNICOS Y REDES S.A.C.	MZA. D LOTE. 11 URB. EL TREBOL DE SANTA CLARA AREQUIPA - AREQUIPA - SOCABAYA			6
191	PROVEEDOR	20609355582	GRUPO ELECTRO SOLAR E.I.R.L.	CAL.PIZARRO NRO. 301A AREQUIPA - AREQUIPA - AREQUIPA			6
192	PROVEEDOR	20609911451	GRUPO FERRETERO VARGAS S.A.C.	AV. ANDRES A. CACERES NRO. S/N INT. 10 OTR. C.C GRATERSA PASADIZO 9 (INT. 10 Y 11 FRENTE AL TERMINAL TERRESTR) AREQUIPA - AREQUIPA - JOSE LUIS BUSTAMANTE Y RIVERO			6
193	PROVEEDOR	20608196839	GRUPO GALAMOTORS MULTISERVICIOS S.A.C.	OTR.ZONA B MZA. I LOTE. 11 OTR. P.T PAMPA DE CAMARONES (ESPALDAS DE COMISARIA PAMPA DE CAMARONES) AREQUIPA - AREQUIPA - SACHACA		galarza_988@hotmail.com	6
194	PROVEEDOR	20558053691	GRUPO GARCIA TOLEDO S.A.C	CAL.PAMPITA ZEVALLOS NRO. 175 (ANTIQUILLA) AREQUIPA - AREQUIPA - YANAHUARA	942 454 052	arequipa@olvaaqp.com	6
195	PROVEEDOR	20613051016	GRUPO INNOVA A3 S.A.C.	CAL.COMERCIO NRO. 442 AREQUIPA - ISLAY - MOLLENDO			6
196	PROVEEDOR	20609940132	GRUPO RJ KALU S.A.C.	CAL.OCTAVIO MUÑOZ NAJAR NRO. 229 INT. B URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
197	PROVEEDOR	20613431072	GRUPO VIANQA G & J CONVENCIONES E.I.R.L.	JR. JORGE CHAVEZ NRO. 237 OTR. CERCADO (COSTADO DE NOTARIA QUINTANILLA) PUNO - SAN ROMAN - JULIACA	997 021 613	Imperial.hotel.reservas@gmail.com	6
198	PROVEEDOR	10309636142	HANCCO MERMA RODOLFO WALTER	VARIANTE UCHUMAYO KM.2 LOTE B-YANAHUARA-AREQUIPA-AREQUIPA			6
199	PROVEEDOR	20498536884	HARU DISTRIBUCIONES Y REPRESENTACIONES SAC.	CAL SAN JOSE 112 B AREQUIPA AREQUIPA		harusac1@gmail.com	6
200	PROVEEDOR	20602581641	HBA NOTICIAS EMPRESA INDIVIDUAL DE RESPONSABILIDAD LIMITADA - HBA NOTICIAS E.I.R.L.	CAL. PUENTE ARNAO 1302 COO. 14 MIRAFLORES - AREQUIPA - AREQUIPA			6
201	PROVEEDOR	10105287491	HERRERA MOROCHO ROSA LUISA	CAL. GONZALES PRADA NRO. 110 URB. MAGISTERIAL AREQUIPA - AREQUIPA - YANAHUARA			6
202	PROVEEDOR	10308351381	HERRERA ALMONTE ROCIO MARY LUZ	OTR. MZ F LT. 16 F16 URB. NUEVA GENERACION ISLAY MOLLENDO AREQUIPA	910 432 122		6
203	PROVEEDOR	10053525399	HEYSEN TORRES MARCO ANTONIO	CAL. 16 DE MAYO NRO. 122 LORETO - MAYNAS - IQUITOS	965 859 142		6
204	PROVEEDOR	20508565934	HIPERMERCADOS TOTTUS S.A	AV. ANGAMOS ESTE NRO. 1805 INT. P10 (PISO 10 OF 5 Y PISO 11 OF 6A) LIMA - LIMA - SURQUILLO	994 999 666	consultastottuspe@tottus.com.pe	6
205	PROVEEDOR	10296377151	HOLGADO DE CARPIO ELSA	CAL. SAN JOSE 3133-A CERCADO - AREQUIPA - AREQUIPA			6
206	PROVEEDOR	20536557858	HOMECENTER PERUANOS S.A	AV. AVIACION 2405 LIMA LIMA SAN BORJA	01 619 4810		6
207	PROVEEDOR	20609972352	HOT MESS E.I.R.L.	CAL.LOS MERCADERES NRO. 224 INT. 226 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
208	PROVEEDOR	20455259020	HOTELERIA Y SERVICIOS LAS PALMERAS S.A.C.	AV. AREQUIPA NRO. 101 (LA CURVA) AREQUIPA - ISLAY - DEAN VALDIVIA			6
209	PROVEEDOR	10728955762	HUAMAN ALVARADO OSCAR MANUEL	MZA. C LOTE. 22 COO. LOS EUCALIPTOS AREQUIPA-AREQUIPA-ALTO SELVA ALEGRE			6
210	PROVEEDOR	10710757165	HUAMANI HUAIHUA JORGE LUIS PEDRO	AV. AVIACION MZA. F LOTE 8 JUAN VELASCO ALVARADO AREQUIPA- AREQUIPA-CAYMA			6
211	PROVEEDOR	10296045476	HUAMANI SIVINCHA FLORENCIA	AV. KENNEDY NRO. S/N INT. 15 MERCADO MANUEL PRADO PAUCARPATA-AREQUIPA			6
212	PROVEEDOR	10407446823	HUARACHI LEONARDO MERY YANE	CALLE PERU 211 CERCADO AREQUIPA	936 788 589		6
213	PROVEEDOR	10296543379	HUAYTA QUENTA BRIGIDA	AV. PERU S/N C. C. LA ISLA STAND K 2 JOSE LUIS BUSTAMANTE - AREQUIPA -AREQUIPA			6
214	PROVEEDOR	20453918689	IMAGEN ALTERNATIVA S.A.C.	MZA. F LOTE. 7 URB. CORAZON DE MARIA AREQUIPA - AREQUIPA - JOSE LUIS BUSTAMANTE Y RIVERO		produccion@feriaregionaldevivienda.com	6
215	PROVEEDOR	20606309776	IMPERA TOTAL SOCIEDAD ANONIMA CERRADA	AV. MARISCAL CASTILLA NRO. 162 AREQUIPA - AREQUIPA - AREQUIPA			6
216	PROVEEDOR	20603183291	IMPORT RAMBO EIRL.	AV. EJERCITO 301-A YANAHUARA AREQUIPA	958 272 725	raf_01911@hotmail.com	6
217	PROVEEDOR	20603509502	IMPORTACIONES ERAZO S.R.L.	PJ. SECTOR 1 MZA. A ASC. STAND 07 DE LA ASOCIACION COMERCIAL ASPPROMAC DON MANUEL AREQUIPA - AREQUIPA - MIRAFLORES	986 784 919	importacioneseserazo@hotmail.com	6
218	PROVEEDOR	20601633567	IMPORTACIONES MISTI E.I.R.L.	MZA. I LOTE. 18 URB. PUERTA VERDE (POR C.C. SIGLO XX DEL AVELINO CACERES) AREQUIPA - AREQUIPA - JOSE LUIS BUSTAMANTE Y RIVERO			6
219	PROVEEDOR	20612774529	IMPORTACIONES SYR PERU E.I.R.L.	AV. ETAPA V MUSA MZA. H LOTE. 9 COO. MUSA ETAPA V LIMA - LIMA - LA MOLINA	997 620 496		6
220	PROVEEDOR	10297358320	INCA MINAURO GREGORIA	CAL. SAN CAMILO 204 AREQUIPA - AREQUIPA - AREQUIPA	954 373 572		6
221	PROVEEDOR	20433469039	INCHCAPE LATAM PERU S.A.	AV. MORRO SOLAR NRO. 812 URB. SANTA TERESA LIMA - LIMA - SANTIAGO DE SURCO			6
222	PROVEEDOR	20601946140	INLOG INSTITUTO PERUANO DE LOGISTICA APLICADA	JR. MONTERREY NRO. 373 DPTO. 504 URB. CHACARILLA DEL ESTANQUE LIMA - LIMA - SANTIAGO DE SURCO			6
223	PROVEEDOR	20434910324	INTECSA MEDIA S.A.C.	AV. BOLOGNESI 315 DPTO. 301 YANAHUARA - AREQUIPA - AREQUIPA			6
224	PROVEEDOR	20509023663	INTERNATIONAL SECURITY CENTRAL S.A.C.	JR. MANUEL ARRISUEÑO NRO. 676 (PISO 1) LIMA - LIMA - LA VICTORIA		gerenciacomercial@iscperu.pe	6
225	PROVEEDOR	20605256148	INTI NOVA S.A.C.	JR. MARCELINO CCOLQUE MZA. B LOTE. 02 C.P. SUDADERO MADRE DE DIOS - TAMBOPATA - LAS PIEDRAS			6
226	PROVEEDOR	20608679015	INVERCIONES LUZ GUIA EIRL.	CAL. PIZARRO 213 INT. 102 AREQUIPA - AREQUIPA - AREQUIPA	959 575 232		6
227	PROVEEDOR	20613107968	INVERSIONES & NEGOCIOS PERU MUNDO S.A.C.S.	JR. MONSEFU NRO. 565 (ALT CDRA 14 AV. ARGENTINA) LIMA - LIMA - LIMA	979 610246	inversionesnegocios@applitech.pe	6
228	PROVEEDOR	20600519515	INVERSIONES & MULTISERVICIOS LA SOLUCION AQP S.A.C.	CAL. COLON 104 INT. 6 AREQUIPA - AREQUIPA - AREQUIPA	957 889 335		6
229	PROVEEDOR	20498522662	INVERSIONES FERRETERAS INDUSTRIALES ELECTRICAS E.I.R.L.	CAL.ALTO DE LA LUNA NRO. 304 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA		inversiones.fiel.aqp@gmail.com	6
230	PROVEEDOR	20454077645	INVERSIONES GRANMA S.A.C.	CAL.MIGUEL GRAU O CUESTA DEL OLIVO NRO. 200 BAR. YANAHUARA AREQUIPA - AREQUIPA - YANAHUARA			6
231	PROVEEDOR	20609358620	INVERSIONES MANUBE E.I.R.L.	AV. VIRGEN DEL PILAR NRO. 70 INT. D272 SEC. 8 - CENTRO COMERCIAL DON MANUEL ASPROMAC (OVALO MARSICAL CASTILLA) AREQUIPA - AREQUIPA - AREQUIPA			6
232	PROVEEDOR	20133176587	INSTRUMENTAL MEDICO MEJIA EIRLTDA.	AV. SIGLO XX NRO. 120 INT. 454 C.C.LA GARN VIA AREQUIPA - AREQUIPA - AREQUIPA			6
233	PROVEEDOR	20603381697	INVERSIONES URBANISTICAS OPERADORA S.A.	CAL.DEAN VALDIVIA NRO. 148 INT. 1401 URB. JARDIN (EDIFICIO PLATINUM) LIMA - LIMA - SAN ISIDRO	946 121 272	dcuba@apparka.com	6
234	PROVEEDOR	20602517277	ITELCOMPERÚ S.A.C.	V. SEPULVEDA NRO. 330 AREQUIPA - AREQUIPA - MIRAFLORES	054-369206	aticona@itelcomperu.com	6
235	PROVEEDOR	10472531528	ITO AGUILAR MIRIAM LIZET	CAL. SAN JUAN DE DIOS 410B AREQUIPA - AREQUIPA - AREQUIPA	923 463 780		6
236	PROVEEDOR	10021477481	JALIRE MOZO REGINA	AV. PACIFICO 404 P.J. MIGUEL GRAU ZN. A MZA. 52 LOTE 20			6
237	PROVEEDOR	10437348117	JARA VALERIANO MARCIA CECILIA	CAL. 8 DE OCTUBRE URB. LEON DEL SUR MZA. D LOTE. 5 JACOBO HUNTER-AREQUIPA-AREQUIPA			6
238	PROVEEDOR	10292061230	JARATA CHOQUE FERNANDO MAXIMILIANO	CALLE RIVERO 304 CERCADO AREQUIPA AREQUIPA AREQUIPA			6
239	PROVEEDOR	20455042128	JDSAK & DARIL E.I.R.L.	AV. ALTO DE LA LUNA M-2 NRO. 105 P.J. CAMPO MARTE AREQUIPA - AREQUIPA - PAUCARPATA	999018148	darilcomputadoras@outlook.com	6
240	PROVEEDOR	10295563091	JOVE ZAPANA DE BENAVIDES AMELIA HERMEGILDA	CAL. SAN JUAN DE DIOS NRO 559 AREQUIPA - AREQUIPA - AREQUIPA	958 259 703		6
241	PROVEEDOR	10463188144	JUAN QUISPE ATAJO	AV. DOLORES NRO. 133 AREQUIPA JOSE LUIS B.Y RIVERO			6
242	PROVEEDOR	20492942121	KALLPA SECURITIES SOCIEDAD AGENTE DE BOLSA S.A.	JR. MONTEROSA NRO. 233 INT. 902 URB. CHACARILLA DEL ESTANQUE  LIMA - LIMA - SANTIAGO DE SURCO	(51 1) 630-7500	atcliente@kallpasab.com	6
243	PROVEEDOR	20600631137	KALLPA TECHNOLOGY S.A.C.	CAL.GERMAN SCHREIBER NRO. 276 URB. SANTA ANA (ENTRE LA CUAD. 1Y2 DE CANAVAL Y MOREYRA) LIMA - LIMA - SAN ISIDRO	01 748-3727	ventas@kallpatechnology.com	6
244	PROVEEDOR	20606696036	KAYZEN VENTAS Y SERVICIOS E.I.R.L.	CAL.PAUCARPATA NRO. 130 INT. 211 URB. MUNICIPAL AREQUIPA - AREQUIPA - AREQUIPA	914 562 305		6
245	PROVEEDOR	20602460143	KEROS AQP E.I.R.L.	CAL.DEAN VALDIVIA NRO. 317A AREQUIPA - AREQUIPA - AREQUIPA			6
246	PROVEEDOR	20100210909	LA POSITIVA SEGUROS Y REASEGUROS S.A.	CAL FRANCISCO MASIAS 370 LIMA LIMA - SAN ISIDRO	01 211 0211	www.lapositiva.com.pe	6
247	PROVEEDOR	20454073143	LA POSITIVA VIDA SEGUROS Y REASEGUROS	CAL.FRANCISCO MASIAS NRO. 370 LIMA - LIMA - SAN ISIDRO	01 211 0211	www.lapositiva.com.pe	6
248	PROVEEDOR	10308543566	LARICO COAQUIRA JUAN ALBERTO	AV. ERNESTO DE OZAVAL N° 305-A  PUNTA DE BOMBON	981 815 990		6
249	PROVEEDOR	10763895462	LAURA CRUZ DAVID DARIO	MZA. L LOTE. 13 ASENT. C1 AREQUIPA - CAYLLOMA - MAJES	981 285 745		6
250	PROVEEDOR	20456149996	LEON TEJADA INVERSIONES S.R.L.	MZA. A LOTE. 1 COO. COVISEAL AREQUIPA - AREQUIPA - PAUCARPATA	958 333 186		6
251	PROVEEDOR	20455306478	LIBRERIA VICTORIA S.R.L.	CAL.CONSUELO NRO. 106 AREQUIPA - AREQUIPA - AREQUIPA			6
252	PROVEEDOR	10308612223	LIMA CRUZ VICTOR JOHNNY	AV. PRO HOGAR 112 MIRAFLORES-AREQUIPA-AREQUIPA			6
253	PROVEEDOR	10400420187	LLASA PAUCCARA HONORATO	UPIS. BELAUNDE MZA. M LOTE. 15 PUNTA DE BOMBON - ISLAY - AREQUIPA			6
254	PROVEEDOR	10462581942	LLONTOP ZUMAETA EDGARD JUNIOR´S	CAL. 28 DE JULIO NRO. 402 URB. LA TOMILLA AREQUIPA - AREQUIPA - CAYMA			6
255	PROVEEDOR	10410361103	LOAYZA CONDORI GRIMALDO	CALLE PERU 228 AREQUIPA - AREQUIPA - AREQUIPA	967 566 109	grand.loanz@gmail.com	6
256	PROVEEDOR	10722066192	LOAYZA VALDIVIA ANGELO MANUEL	CAL. LOS JAZMINES MZA. C LOTE. 3 PT. PAMPAS NUEVAS AREQUIPA\r\nAREQUIPA TIABAYA			6
257	PROVEEDOR	20454201672	LOS GIRASOLES GRASS SERVICE E.I.R.L.	AV. FERNANDINI NRO. 145B AREQUIPA - AREQUIPA - SACHACA			6
258	PROVEEDOR	20606219653	LUDAZA SERVICIOS GENERALES E.I.R.L.	AV. BUENA VISTA NRO. 1 FND. FUNDO BUENA VISTA (CONVENTO LAS CARMELITAS.ALTO LA VILLA) MOQUEGUA - MARISCAL NIETO - MOQUEGUA			6
259	PROVEEDOR	20455439940	LUVE SAC.	CAL. MERCADERES 121 AREQUIPA-AREQUIPA	966 358 550		6
260	PROVEEDOR	20603413734	M & L PROFESSIONAL E.I.R.L.	MZA. C LOTE. 22 URB. LA ALBORADA AREQUIPA - AREQUIPA - AREQUIPA	054 212360	adrianaamylprofessional@gmail.com	6
261	PROVEEDOR	10295527469	MACCAPA CCASA LUCIA				6
262	PROVEEDOR	10452293507	MACHACA APAZA FERNANDO NELSON	CAL. EGUILUZ NRO. 233 AREQUIPA ISLAY PUNTA DE BOMBON	900 374 951		6
263	PROVEEDOR	20533039601	MAFERANA TELECOMUNICACIONES S.A.C.	JR. BRONSINO NRO. 501 URB. SAN BORJA (ALT CDRA 34 AV JAVIER PRADO ESTE) LIMA - LIMA - SAN BORJA	053-491964	callcenter@cableclub.com.pe	6
264	PROVEEDOR	20455104336	MAGIC LAUNDRY LAVANDERIAS S.A.C.	CAL.MARIANO MELGAR NRO. 104 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
265	PROVEEDOR	10726655664	MAGUIÑA RODRIGUEZ ALEXIA CAMILA	CAL. JOSE GALVEZ NRO. 103 P.J. INDEPENDENCIA ZN. A ALTO SELVA ALEGRE - AREQUIPA - AREQUIPA			6
266	PROVEEDOR	20601965365	MAISAT EIRL.	C-07 URB. VILLA SALAVERRY JACOBO HUNTER AREQUIPA	925 243 009		6
267	PROVEEDOR	20492092313	MAKRO SUPERMAYORISTA S.A.	AV. JORGE CHAVEZ NRO. 1218 LIMA - LIMA - SANTIAGO DE SURCO		www.makro.pe	6
268	PROVEEDOR	20492092133	MAKRO SUPERMAYORISTA S.A.	AV. JORGE CHAVEZ 1218 SANTIAGO DE SURCO LIMA - LIMA	054 605403		6
269	PROVEEDOR	10414906023	MALAGA TERRAZAS VERONICA AMPARO	URB. VALLE ESCONDIDO Mz E LOTE. 1 NRO. 502 CAYMA - AREQUIPA - AREQUIPA			6
270	PROVEEDOR	10297312907	MAMANI CUTIPA LILIANA JULIA	CALLE OCTAVIO MUÑOZ NAJAR 136 AREQUIPA - AREQUIPA - AREQUIPA			6
271	PROVEEDOR	10402637671	MAMANI QUISPE RODE IRENE	PRO. CALLE AYACUCHO NRO. 304 AREQUIPA - AREQUIPA - AREQUIPA	986 698 173		6
272	PROVEEDOR	10047241109	MAMANI RAMOS VICENTE	P.J. ISRAEL L-4 PAUCARPATA AREQUIPA AREQUIPA	959 832 220		6
273	PROVEEDOR	10763982438	MAMANI ROJAS JEAN ARNOLD	CAL. LAS VIÑAS URB. LAS VIÑAS MOQUEGUA MARISCAL NIETO MOQUEGUA			6
274	PROVEEDOR	10295731465	MAMANI VILCA ALBERTO	CAL. PUENTE BOLOGNESI 345 AREQUIPA - AREQUIPA - AREQUIPA	959 917 713		6
275	PROVEEDOR	10294482607	MANGO APAZA SOFIA	C.C. LAS MALVINAS AV. SIMON BOLIVAR 1100 MARIANO MELGAR - AREQUIPA - AREQUIPA	054 409 609	sofiamangoapaza@gmail.com	6
276	PROVEEDOR	20600883594	MANGO HOSTEL BED & BREAKFAST S.R.L. - MANGO HOSTEL B & B S.R.L.	CAL.LA MERCED NRO. 131 (FRENTE AL BANCO FINANCIERO) AREQUIPA - AREQUIPA - AREQUIPA	054 315767	mangohostel1@gmail.com	6
277	PROVEEDOR	10448210923	MANRIQUE BUITRON NATHALI MARIETTA	CALLE SANTA MARTA 102 ZONA			6
278	PROVEEDOR	10412236284	MANRIQUE QUENAYA RONNY JOSE	CALLE DEAN VALDIVIA 333-A AL COSTADO DEL SUPER SPORT			6
279	PROVEEDOR	10416462831	MANSILLA GUTIERREZ MARCO ANTONIO	CAL. 1 MZA. D LOTE. 26 URB. HOYOS RUBIO AREQUIPA - AREQUIPA - ALTO SELVA ALEGRE			6
280	PROVEEDOR	10743015741	MANUEL MALDONADO JOSELYN	CAL. MANUEL MUÑOZ NAJAR			6
281	PROVEEDOR	10714322953	MANUELO PANIHUARA ALEX JORDAN	AV. SAN MARTIN DE SOCABAYA N°222 URB. SAN MARTIN DE SOCABAYA ARERQUIPA			6
282	PROVEEDOR	20418896915	MAPFRE PERU COMPAÑIA DE SEGUROS Y REASEGUROS	AV. ARMENDARIZ NRO. 345 URB. ARMENDARIZ LIMA - LIMA - MIRAFLORES	054 382 222	si24soatdelivery@mapfre.com.pe	6
283	PROVEEDOR	20517182673	MAPFRE PERU S.A. ENTIDAD PRESTADORA DE SALUD	AV. ARMENDARIZ NRO. 345 URB. ARMENDARIZ LIMA - LIMA - MIRAFLORES	213 9161		6
284	PROVEEDOR	20497803463	MAS VENTAS E.I.R.L.	CAL.PIEROLA NRO. 428 (ESQ. CA. ALTO DE LA LUNA N° 201-A) AREQUIPA - AREQUIPA - AREQUIPA	054 233 149		6
285	PROVEEDOR	20608210475	MATIZADOS EL PINTOR E.I.R.L.	AV. MARISCAL CASTILLA NRO. 737C (A 1 CDRA. DEL OVALO DE MARISCAL CASTILLA) AREQUIPA - AREQUIPA - MARIANO MELGAR			6
286	PROVEEDOR	20559169774	MAVI PLASTIC EIRL	CAL.SAN CAMILO NRO. 335 (ENTRE PIZARRO Y SAN CAMILO) AREQUIPA - AREQUIPA - AREQUIPA			6
287	PROVEEDOR	20539347064	MAXIM SERVICIOS EIRL.	CAR.PANAMERICANA SUR KM. 1045 (GRIFO EL FISCAL POBLACION) AREQUIPA - ISLAY - COCACHACRA			6
288	PROVEEDOR	20610893733	MELI UNIFORM E.I.R.L.	CAL.PERU NRO. 304 AREQUIPA - AREQUIPA - AREQUIPA	958 440 934		6
289	PROVEEDOR	10453491329	MENDOZA ZEVALLOS MELVI PAULETTE	CAL. 28 DE JULIO 230 URB. CERCADO , AREQUIPA , AREQUIPA - AREQUIPA	958 200 412	comercialvictor@gmail.com	6
290	PROVEEDOR	20512002090	MIFARMA S.A.C.	CAL.VICTOR ALZAMORA NRO. 147 URB. SANTA CATALINA LIMA - LIMA - LA VICTORIA		www.mifarma.com.pe	6
291	PROVEEDOR	20537630222	MINISTERIO DE CULTURA	AV. JAVIER PRADO ESTE NRO. 2465 LIMA - LIMA - SAN BORJA			6
292	PROVEEDOR	20602998593	MISTICOM FIBRA OPTICA S.A.C.	CAL.AMBROSIO VUCETICH NRO. 130 INT. 1005 URB. PARQUE INDUSTRIAL AREQUIPA - AREQUIPA - AREQUIPA			6
293	PROVEEDOR	20606821868	MIZZA TOOLS E.I.R.L.	AV. JESUS NRO. 298 INT. 150 C.C. LAS MALVINAS (ENTRE AV LIMA Y AV JESUS) AREQUIPA - AREQUIPA - AREQUIPA			6
294	PROVEEDOR	10450762275	MONTECINOS QUISPE VERONICA	CAL. CHABUCA GRANDA MZA. B LOTE 1 CERRO APARECIDA SACHACA AREQUIPA - AREQUIPA			6
295	PROVEEDOR	10802141501	MONTIEL QUISPE LUIS ALBERTO	AV. CONVENCIONES E 10 URB. FUNDO EL ROSARIO JOSE LUIS BUSTAMANTE Y RIVERO - AREQUIPA - AREQUIPA			6
296	PROVEEDOR	10454473766	MORALES CABRERA JUAN CARLOS	MZA. I LOTE 4 URB. CABAÑA MARIA AREQUIPA - AREQUIPA - AREQUIPA	977 773 283		6
297	PROVEEDOR	10407974137	MORALES TICONA MIGUELINA	SECT4 PUERTA 5 PASAJE 4 J 9 ASOCIACION COMERCIAL DON AREQUIPA - AREQUIPA - AREQUIPA			6
298	PROVEEDOR	10401958644	MOROCCO LAZARO GLORIA SONIA	AV. JESUS 298 OTR. ASOCIACION LAS MALVINAS INT. 151	961673584		6
299	PROVEEDOR	10781134894	MOROCCO QUECARA JUANA MILAGROS MELANIA	AV. VIRGEN DEL PILAR SEC 9 C 11 C.C. ASPROMAC DON MANUEL AREQUIPA- AREQUIPA			6
300	PROVEEDOR	10296346034	MOROTE VALENZA AUGUSTO	CAL. SANTA MARTA 317-B CERCADO - AREQUIPA - AREQUIPA			6
301	PROVEEDOR	20525107915	MOTORLINK SOCIEDAD ANONIMA CERRADA	AV. REPUBLICA DE PANAMA NRO. 3461 INT. 1301 URB. EL PALOMAR LIMA - LIMA - SAN ISIDRO			6
302	PROVEEDOR	20555190132	MT INDUSTRIAL S.A.C.	AV. ARGENTINA NRO. 2317 PROV. CONST. DEL CALLAO - PROV. CONST. DEL CALLAO - CALLAO	619 0500	ventas@sole.com.pe	6
303	PROVEEDOR	20454645121	MUEBLES KELLY E.I.R.L.	CAL.MANUEL MUÑOZ NAJAR NRO. 329 AREQUIPA - AREQUIPA - MIRAFLORES	054 529563		6
304	PROVEEDOR	20606674539	MULTIMUEBLES AREQUIPA S.A.C.	AV. MARISCAL RAMON CASTILLA NRO. 210 URB. LA VICTORIA AREQUIPA - AREQUIPA - AREQUIPA			6
305	PROVEEDOR	20413774960	MULTIPRODUCTOS MARY EIRL.	CALLE PIEROLA 557 AREQUIPA AREQUIPA	054 717205	maryecv@hotmail.com	6
306	PROVEEDOR	20608306090	MUNDO AUTO CAR SOCIEDAD ANONIMA CERRADA	AV. TAHUAYCANI MZA. C LOTE. 5 URB. EL OLIVAR AREQUIPA - AREQUIPA - SACHACA	998 388 822		6
307	PROVEEDOR	20608728679	NEVTE INVERSIONES GENERALES SOCIEDAD ANONIMA CERRADA	CAL.AYAVIRI NRO. 203 URB. SAN MARTIN DE SOCABAYA AREQUIPA - AREQUIPA			6
308	PROVEEDOR	10294070902	NIETO BARRIOS MARCO ANTONIO	MZA. I LOTE 5 ASC. JAVIER HERAUD AREQUIPA - AREQUIPA - ALTO SELVA ALEGRE			6
309	PROVEEDOR	10428493970	NIETO BRICEÑO RAMIRO EFRAIN	AV. LIMA 406-A VALLECITO AREQUIPA - AREQUIPA			6
310	PROVEEDOR	10740516111	NIETO LIMA RICARDO ANDREE	MZA. I LOTE, 5ASC, JAVIER HERAUD AREQUIPA-AREQUIPA-ALTO SELVA ALEGRE			6
311	PROVEEDOR	10418224695	NINA RIVAS ERIK ALBERTO	MZA. F LOTE. 04 APV. VILLA MAGISTERIAL MOQUEGUA - MARISCAL NIETO -MOQUEGUA			6
312	PROVEEDOR	20555797509	NOVO COLORS SAC.	CAL.OCTAVIO MUÑOZ NAJAR NRO. 223 INT. 234 AREQUIPA - AREQUIPA - AREQUIPA	980 656 933		6
313	PROVEEDOR	10292460851	NUNEZ BARRIONUEVO ALVARO FEDERICO	CAL. SANCHEZ TRUJILLO NRO. 204 COO. NRO 14 AREQUIPA - AREQUIPA - MIRAFLORES			6
314	PROVEEDOR	20600940407	NVERSIONES COMERCIALES CEBLAZ SOCIEDAD ANONIMA CERRADA - INCOCEB S.A.C.	AV. PROLONGACION EJERCITO NRO. 508 (A UNA CUADRA DE CLINICA SAN JUAN DE DIOS) AREQUIPA - AREQUIPA - CERRO COLORADO			6
315	PROVEEDOR	10722132560	OCAMPO VILLAFUERTE KENIA SUSAN	MZA. H LOTE 19 ASC. ELTREBOL DE UCHUMAYO AREQUIPA - AREQUIPA - UCHUMAYO	931 367 533	gerenciavillaocampo@gmail.com	6
316	PROVEEDOR	20602122779	OPERADORA LCPM S.A.C.	AV. DE LA MARINA NRO. 1628 URB. COPERPERU LIMA - LIMA - PUEBLO LIBRE (MAGDALENA VIEJA)			6
317	PROVEEDOR	20601467799	ORDOÑEZ TODOPAPEL S.A.C. - ORDOÑEZ TP S.A.C.	CAL.PIZARRO NRO. 122 AREQUIPA - AREQUIPA - AREQUIPA	054 226 246		6
318	PROVEEDOR	20612686573	OVERGAM PERU S.A.C.	CAL.SAN JUAN DE DIOS LOTE. 559 INT. 23 OTR. LA BARRACA AREQUIPA - AREQUIPA - AREQUIPA			6
319	PROVEEDOR	20539658141	PACHAMAMA GOURMET SA	CALLE MERCADERES 141 - AREQUIPA			6
321	PROVEEDOR	10457968774	PACHECO JUAN CARLOS	MZA. N LOTE 11 CP. LA PUNTA DE BOMBON - ISLAY - MOLLENDO - AREQUIPA	933 059 127		6
322	PROVEEDOR	10423707131	PACHECO MARROQUIN JOSE LUIS	URB. RODANTES DEL SUR E-15 JLBYR AREQUIPA - AREQUIPA - AREQUIPA	944 259 208		6
323	PROVEEDOR	20455804311	PACIFICO TOUR & SERVICIOS GENERALES S.R.L.	CAL.JOSE OLAYA NRO. 106 URB. TUPAC AMARU AREQUIPA - AREQUIPA - CERRO COLORADO			6
324	PROVEEDOR	10292237591	PALACIOS ROMAN JULIA AMPARITO				6
325	PROVEEDOR	20455311048	PAPELES Y CARTULINAS SOCIEDAD ANONIMA CERRADA - PAYCAR S.A.C.	CAL.PIZARRO NRO. 122 AREQUIPA - AREQUIPA - AREQUIPA	054-247212		6
326	PROVEEDOR	20608636588	PARADA 48 S.A.C.	MZA. Y-1 LOTE. 2 OTR. A.P.ASOC.DE VIV. TALLER Y COMERCIO AA.HH. PROGRESO 48 ZN. 1 (COSTADO PLAZA KM 48 PANAMERICANA-INTEROC) AREQUIPA - AREQUIPA - LA JOYA			6
327	PROVEEDOR	20613500503	PARADA XPRESS 48 S.A.C.	MZA. Q LOTE. 12 A.H. PROGRESO AREQUIPA - AREQUIPA - LA JOYA	942 342 231		6
328	PROVEEDOR	10442077831	PAREDES PANIURA ZECARLOS ROBERTO	S/N SECTOR LAS PAMPAS NUEVAS LATERAL 27 CAPILLA VIRGEN DE CHAPI MOLLENDO ISLAY AREQUIPA			6
329	PROVEEDOR	10024357894	PAREDES YUCRA RUBEN	JIRON RAMON CASTILLA 516 JULIACA SAN ROMAN PUNO	954 444 405	rparedesyucra@gmail.com	6
330	PROVEEDOR	10410543392	PARI CANAZA CLAUDIA	AV. JESUS TIENDA 12B C.C. DIV 100 AREQUIPA-AREQUIPA-AREQUIPA			6
331	PROVEEDOR	20455434123	PASTELERIA ASTORIA S.R.L.	CAL.SANTO DOMINGO NRO. 130 AREQUIPA - AREQUIPA - AREQUIPA	054 213 352	www.astoria.com.pe	6
332	PROVEEDOR	20601437644	PAVENTH E.I.R.L	MZA. F LOTE. 4 URB. LA SEÑORIAL (2CDRAS ARRIBA DE LA NOTARIA R. VELARDE) AREQUIPA - AREQUIPA - CAYMA	054 772 190	Paventh_eirl@hotmail.con	6
333	PROVEEDOR	20454160381	PLAYER'S SPORT S.R.L.	CAL.DEAN VALDIVIA NRO. 314 INT. 225 (A MEDIA CUADRA PARQUE DUHAMEL) AREQUIPA - AREQUIPA - AREQUIPA			6
334	PROVEEDOR	10294095158	PERALTA RODRIGUEZ JOE ROBERT	CAL. DEAN VALDIVIA 216 - CERCADO, AREQUIPA, AREQUIPA, AREQUIPA	200 065	piñateriacristorey@facturaperu.co,.pe	6
335	PROVEEDOR	10445314965	PEREZ CHECALLA FLORA	C.P. SAN ANTONIO MZA. B-01 AVP CESAR VALLEJO MOQUEGUA - MARISCAL NIENTO	932 721 988		6
336	PROVEEDOR	20454836066	PERUANA DE INFORMATICA SOCIEDAD ANONIMA CERRADA	CAL.OCTAVIO MUÑOZ NAJAR NRO. 223B URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	973 822 146	jmorales@peruanadeinformatica.com.pe	6
337	PROVEEDOR	15612682230	PINEDA LOPEZ DEIVIS JESUS	CAL. MALECON CANADA MZA. K LOTE. 10 SANTO DOMINGO AREQUIPA - AREQUIPA - MARIANO MELGAR			6
338	PROVEEDOR	10296775369	PINTO SANTOS DE VELA HORVIET VICTORIA		944 731 180		6
339	PROVEEDOR	10308541792	POMARE CALLO AUGUSTO JONNY	CAL. RIVERO NRO. 306 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
340	PROVEEDOR	10294229316	POLANCO MONTES ROSA DEL CARMEN	CAL. SAN JUAN DE DIOS N° 563 INT. 100 C.C. LA BARRACA AREQUIPA - AREQUIPA			6
341	PROVEEDOR	10292716627	PORTUGAL GALDOS JAIME ALFREDO	OCTAVIO MUÑOZ NAJAR 241 CERCADO AREQUIPA - AREQUIPA			6
342	PROVEEDOR	20612879398	POWERFUL HOTEL COMPANY S.A.C.	CAL.MALAGA GRENET NRO. 105 URB. MAGISTERIAL (UNA CUADRA PARQUE LIBERTAD DE EXPRESION) AREQUIPA - AREQUIPA - YANAHUARA			6
343	PROVEEDOR	20608934163	POWER GAMER AQP E.I.R.L.	CAL.OCTAVIO MUÑOZ NAJAR NRO. 223 INT. 104 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
344	PROVEEDOR	10296368372	PRADO HUACO RICARDO PABLO	MZA. I LOTE. 13 URB. LAS FLORES ZN 7 AREQUIPA - AREQUIPA - CERRO COLORADO			6
346	PROVEEDOR	20613463403	PRECIOS COMODOS DOS POR UNO SAC.	CALLE PERU 318 GALERIAS EL VIRREY AREQUIPA AREQUIPA		admin@om.net.pe	6
347	PROVEEDOR	20539615760	PRIMER CAFÉ E.I.R.L.	AV. ESTADOS UNIDOS NRO. 401C AREQUIPA - AREQUIPA - JOSE LUIS BUSTAMANTE Y RIVERO			6
348	PROVEEDOR	20611973463	PRODUCTOS Y SERVICIOS BLESSING OF GOD E.I.R.L.	MZA. K LOTE. 6 A.H. ELMER FAUCETT-PROFAM SECT III AREQUIPA - AREQUIPA - YURA	958 675 592		6
349	PROVEEDOR	20517930998	PROSEGUR ACTIVA PERU S.A.	AV. REPUBLICA DE PANAMA NRO. 3890 LIMA - LIMA - SURQUILLO	01 513 8686		6
350	PROVEEDOR	20517207331	PROTECTA S.A. COMPAÑIA DE SEGUROS	AV. DOMINGO ORUE NRO. 165 LIMA - LIMA - SURQUILLO	(511) 391 3030	clientes@protectasecurity.pe	6
351	PROVEEDOR	20454726473	PUBLICIDAD DIGITAL PERÚ E.I.R.L. - PD PERÚ E.I.R.L.	CAL.SANTO DOMINGO NRO. 401 INT. E AREQUIPA - AREQUIPA - AREQUIPA	054 331865	ventas@pdperu.com	6
352	PROVEEDOR	20559224031	PULSO CREATIVO S.R.L.	CAL.7 DE AGOSTO MZA. K LOTE. 20B P.J. CIUDAD BLANCA (ZONA B) AREQUIPA - AREQUIPA - PAUCARPATA			6
353	PROVEEDOR	10803851846	PUMA FELICIANO RAUL CELEDONIO	CAL, SAN CRISTOBAL  MZA. E LOTE. 09 P.J. MARISCAL NIETO MOQUEGUA - MARISCAL NIETO - MOQUEGUA			6
354	PROVEEDOR	20455492751	PUNTO.COM AREQUIPA E.I.R.L.	CAL.SIGLO XX NRO. 204 INT. D-6 CENTRO COMERCIAL EL REY AREQUIPA - AREQUIPA - AREQUIPA		punto.comarequipa@gmail.com	6
355	PROVEEDOR	20601750105	QUIMICA EL MISTI EIRL.	CALLE COLON 123-A CERCADO AREQUIPA - AREQUIPA	902 801 100	quimicamisti@gmail.com	6
356	PROVEEDOR	10422631777	QUISPE ARMUTO DE MOLINA JUANA VERONICA	MZA. J 2 LOTE 2 URB TTIO CUSCO - CUSCO - WANCHAQ	949 838 504		6
358	PROVEEDOR	10705163966	QUISPE HUAYTA JHOIS ESTEFANY DEL CARMEN	MZA. E LOTE. 14 23 DE JUNIO, AREQUIPA - AREQUIPA - SACHACA			6
359	PROVEEDOR	10297318522	QUISPE JARITA DANILA ELIZABETH	CAL. TENIENTE FERRE 125 FTE. FERIA ALTIPLANO.1/2 CDRA TORRE CONT MIRAFLORES - AREQUIPA - AREQUIPA			6
360	PROVEEDOR	10306750637	QUISPE LINO ROSARIO	AV. JORGE CHAVEZ NRO. 297 INT. D-3B AREQUIPA - AREQUIPA - AREQUIPA	926 416 964		6
361	PROVEEDOR	10429515331	QUISPE PATIÑO YULIANA MILAGROS	CAL VIRGEN DEL PILAR 154 C.C. DON MANUEL PUERTA 8 INTERIOR SECTOR 8 MZ STAN 17			6
362	PROVEEDOR	10415132854	QUISPE RIVERA JHON ROSI	AV. VENEZUELA 110 COO. FERROVIARIOS AREQUIPA - AREQUIPA - AREQUIPA			6
363	PROVEEDOR	10729490020	QUISPE TAPARA EUDES BLADIMI	CAL. VILLALBA NRO. 114C CERCADO AREQUIPA - AREQUIPA - AREQUIPA	054 296 456		6
364	PROVEEDOR	10294115655	QUISPE TICONA HECTOR VALERIO	ZON. B G 11 AAHH. VILLA CONFRATERNIDA A 1 CUADRA DE PLAZA DE TOROS ALTO SELVA ALEGRE - AREQUIPA - AREQUIPA			6
357	PROVEEDOR	10725613046	QUISPE HUALLPA LUIS ALFREDO	JR. CAJAMARCA MZA. 12 LOTE. 2 P.J. ALTO LIBERTAD AREQUIPA AREQUIPA\r\nCERRO COLORADO			6
366	PROVEEDOR	20490525701	R & Q SOLUCIONES S.A.C	AV. PROGRESO 501 HUARANGULLO SACHACA AREQUIPA - AREQUIPA			6
368	PROVEEDOR	20604578541	R & R AQP S.A.C.	CAL.JOSE BAQUIJANO NRO. 155 COO. DE VIVIENDA OBRERA FERROVIARIA LTDA. 20 AREQUIPA - AREQUIPA - AREQUIPA	054 631355	karen.rodriguez@prohygiene.com	6
369	PROVEEDOR	20271691476	RADIO LA EXITOSA S.A.C.	AV. GUARDIA CIVIL NRO. 670 URB. LA CAMPIÑA (PISO 05) LIMA - LIMA - CHORRILLOS	651-4073		6
370	PROVEEDOR	10727581729	RAMIREZ PINO RICARDO MAURICIO	MZA. N LOTE. 10 URB LAS ORQUIDEAS AREQUIPA - AREQUIPA - AREQUIPA	929 123 143		6
371	PROVEEDOR	10402004148	RAMIREZ MARROU MARIANA LORENA	JR. JUSTO ARIAS ARAGUEZ 273 URB. VILLA SOL ETAPA 2 INT. PS 1 (ENTRE UNIVERSITARIA Y PANAMERICANA PISO1)			6
372	PROVEEDOR	10471338228	RAMIREZ MERCADO DAVID STUARD	PJ. HUASCAR MZ. A LOTE 5 URB MISERICORDIA SEÑOR AREQUIPA AREQUIPA AREQUIPA			6
373	PROVEEDOR	10292593215	RAIME COSTILLA EDMUNDO	CAL. CORBACHO 147B AREQUIPA-AREQUIPA-AREQUIPA			6
537	TRABAJADOR	43419761	GABRIELA ERIKA DURAND ORMACHEA				1
374	PROVEEDOR	20378890161	RASH PERU S.R.L	AV. SALAVERRY NRO. 3310 (A DOS CDRAS. AV. EJERCITO) LIMA - LIMA - MAGDALENA DEL MAR		https://www.coolbox.pe/	6
375	PROVEEDOR	20211683199	REAL SYSTEMS S A	AV. ENRIQUE CANAVAL Y MOREYRA NRO. 480 INT. 1701 URB. LIMATAMBO LIMA - LIMA - SAN ISIDRO	989 176 841		6
376	PROVEEDOR	20100202124	REPARACIONES Y SERVICIOS DEL SUR S.A.C.	AV. ALFONSO UGARTE NRO. 250 AREQUIPA - AREQUIPA - AREQUIPA	988 887 087		6
377	PROVEEDOR	20100205492	REPRESENTACIONES INTERNACIONALES S.A.C.	CAL.PIEROLA NRO. 108 INT. B-7 CERCADO (SEGUNDO PISO) AREQUIPA - AREQUIPA - AREQUIPA			6
378	PROVEEDOR	20306637305	REPRESENTACIONES MARTIN S.A.C	PQ. INDUSTRIAL NRO. K-2 INT. 11 PARCELA II (ENTRE AV.PACHACUTEC Y J.VELASCO ALVARADO) LIMA - LIMA - VILLA EL SALVADOR	054 755100		6
379	PROVEEDOR	20602389767	REPRESENTACIONES ZENTENO S.A.C. - REPREZENT S.A.C.	CAL.PIZARRO NRO. 205 AREQUIPA - AREQUIPA - AREQUIPA			6
380	PROVEEDOR	20609748533	RESTO BAR CARRE S.A.C.	OTR.URBANIZACION EL PALACIO MZA. L LOTE. 7 DPTO. 105B URB. EL PALACIO (COLEGIO MAX UHLE) AREQUIPA - AREQUIPA - SACHACA	945 262 021		6
381	PROVEEDOR	20612007099	RH INVERSIONES GRILL MOQUEGUA SOCIEDAD COMERCIAL DE RESPONSABILIDAD LIMITADA	CAL.AYACUCHO NRO. 540 URB. CERCADO (CERCA A LA PLAZA DE ARMAS) MOQUEGUA - MARISCAL NIETO - MOQUEGUA	961 963 091		6
382	PROVEEDOR	20414955020	RIMAC S.A. ENTIDAD PRESTADORA DE SALUD	CAL.EL PARQUE NRO. 149 URB. JARDIN (PISO 2) LIMA - LIMA - SAN ISIDRO	FAX: 4210555		6
383	PROVEEDOR	10404012849	RIVADENEIRA ROALCABA VICTOR MANUEL	PJE. SAN JOSE 104 CIUDAD MI TRABAJO		vrivadeneirar@gmail.com	6
384	PROVEEDOR	20456260595	ROBERTO CACERES FLORES S.R.L.	CAL.EL PALOMAR 107 LOTE. B-3B (A ESPALDAS DEL MERCADO EL PALOMAR) AREQUIPA - AREQUIPA - AREQUIPA			6
385	PROVEEDOR	10404247781	ROJAS MAMANI ELENA	AV. VIRGEN DEL PILAR DEL 70 A MZA.A1-2 SECTOR 04-C.C. ASPROMAC DON MANUEL - AREQUIPA	958 886 821		6
386	PROVEEDOR	10405307800	ROMAN APARICIO OSCAR FRANCISCO	CAL. NICOLAS DE PIEROLA BLOQUE D TIENDA. 18 ETAPA 4, AREQUIPA-AREQUIPA			6
387	PROVEEDOR	10296122357	ROMERO RODRIGUEZ ELIZABETH JACQUELINE	CAL. PUNO 615 MIRAFLORES - AREQUIPA - AREQUIPA			6
388	PROVEEDOR	10296455500	ROMERO RODRIGUEZ JORGE ALBERTO	CAL. PIZARRO CON VICTOR LIRA Nº 419 AREQUIPA - AREQUIPA - AREQUIPA	986 927 717	ferreteriaatlas75@gmail.com	6
367	PROVEEDOR	20610604146	RYR MARKETING SOCIEDAD COMERCIAL DE RESPONSABILIDAD LIMITADA	CAL. PANAMA 323 URB. ALTO SAN MARTIN AREQUIPA - AREQUIPA - AREQUIPA	936 892 927		6
390	PROVEEDOR	20100128056	SAGA FALABELLA S A	AV. PASEO DE LA REPUBLICA NRO. 3220 URB. JARDIN LIMA - LIMA - SAN ISIDRO	(01) 2037050	https://www.falabella.com.pe/	6
391	PROVEEDOR	10434423452	SALCEDO QUENTA BENEDICTA	CAL. REPUBLICA DE CHILE 103 URB. LA NEGRITA GALERIAS, AREQUIPA - AREQUIPA - AREQUIPA	914 333 558		6
392	PROVEEDOR	10726652762	SALINAS RUIZ ALEXANDRA ELIZABETH	MZA. B LOTE 4 LAS MERCEDES PAUCARPATA-AREQUIPA-AREQUIPA			6
393	PROVEEDOR	10297232113	SANCHEZ PALOMINO LUIS FERNANDO	CAL. SAMUEL VELARDE 201 1 201			6
394	PROVEEDOR	10430151431	SANCHEZ CHAMPI JHONY ABEL	S/N OTR. LOS DESAMPARADOS PAGO DE FRENTE GRIFO PRIMAX CERRO COLORADO			6
395	PROVEEDOR	20613366319	SANDY PRO AREQUIPA S.A.C.	CAL.LA MERCED NRO. 201 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA		http://sandypro.pe/	6
396	PROVEEDOR	20523470761	SANITAS PERU S.A. - EPS	CAL.AMADOR MERINO REYNA NRO. 492 URB. JARDIN LIMA - LIMA - SAN ISIDRO	(511) 219-1900	sanitasenlinea@sanitasperu.com	6
397	PROVEEDOR	10296808224	SANTA CRUZ SOLORZANO ROSA SOFIA	CAL.VIRGEN DEL PILAR 70-154 PUERTA 6 SECTOR 4 INT. 5-6 AREQUIPA - AREQUIPA -AREQUIPA			6
398	PROVEEDOR	20449243154	SBJ SERVICIOS GENERALES E.I.R.L.	AV. A.A.CACERES S/N DPTO. S/N FRENTE ISP J.C.MARIATEGUI SAMEGUA - MARISCAL NIETO - MOQUEGUA			6
399	PROVEEDOR	20100211034	SEDAPAR S.A.	CAL.VIRGEN DEL PILAR NRO. 1701 AREQUIPA - AREQUIPA - AREQUIPA	054-606262	www.sedapar.com.pe	6
400	PROVEEDOR	20602602533	SEGYAM E.I.R.L.	JR. EL SOL P.J. CAMPO DE MARTE MZA L LOTE 10 PAUCARPATA-AREQUIPA-AREQUIPA		segyam.consultores@gmail.com	6
401	PROVEEDOR	20601723426	SELECT COMPANY S.A.C.	CAL.TUPAC AMARU NRO. 130 LA TOMILLA (UNA CUADRA ANTES DEL ESTADIO LA TOMILLA) AREQUIPA - AREQUIPA - CAYMA		r.quilluya@scompanysac.com	6
402	PROVEEDOR	20605175822	SEMASUR Y CIA SOCIEDAD COMERCIAL DE RESPONSABILIDAD LIMITADA	MZA. 24 LOTE. 5A C.P. SEMI-RURAL PACHACUTEC GRUPO ZONAL NRO 19, ZONA F (ESQUINA AV. MIGUEL GRAU CON JR. TACNA) AREQUIPA - AREQUIPA - CERRO COLORADO			6
403	PROVEEDOR	20610719181	SERVICIO GENERALES Y CONSULTORIA BRIROLU S.R.L.	AV. CAJAMARCA MZA. T LOTE. 9 P.J. ALTO JESUS AREQUIPA - AREQUIPA - PAUCARPATA		serviciosgeneralesbrirolu@gmail.com	6
404	PROVEEDOR	20605566198	SERVICIOS MINEROS HERRERA S.R.L.	MZA. I LOTE. 4 URB. LAS ORQUIDEAS AREQUIPA - AREQUIPA - AREQUIPA			6
405	PROVEEDOR	20613889672	SERVISOLUCIONES A & C E.I.R.L.	AV. MIGUEL GRAU MZA. C LOTE. 15 P.J. INDEPENDENCIA EL MIRADOR (ESPALDA CAPILLA EL MIRADOR) AREQUIPA - AREQUIPA - ALTO SELVA ALEGRE			6
406	PROVEEDOR	20512528458	SHALOM EMPRESARIAL S.A.C.	AV. MEXICO NRO. 1187 URB. MATUTE LIMA - LIMA - LA VICTORIA	01 5007878	www.shalom.com.pe	6
407	PROVEEDOR	20100188628	SOCIEDAD ELECTRICA DEL SUR OESTE S A	CAL.CONSUELO NRO. 310 AREQUIPA - AREQUIPA - AREQUIPA	054 381188	www.seal.com.pe	6
408	PROVEEDOR	20606109343	SOLANA COMERCIAL S.A.C.	AV. SANTO TORIBIO NRO. 0143 INT. 301 URB. EL ROSARIO LIMA - LIMA - SAN ISIDRO			6
409	PROVEEDOR	20459980963	SOLIDEZ EMPRESARIAL S.A.	AV. CAMINO REAL NRO. 1050 LIMA - LIMA - SAN ISIDRO		www.solidezempresarial.com.pe	6
410	PROVEEDOR	20604255547	SOLTECJS-ASESORIA TECNOLOGIA S.A.C.	AV. PUCARA MZA. I LOTE. 5 INT. 16 CAS. MANPUESTO LA LIBERTAD - TRUJILLO - TRUJILLO		soporte@soltecjs.com	6
411	PROVEEDOR	20601999332	SOLUCIONES EN ACEROS L & K S.A.C.	----SECTOR 9 MZA. Y2 LOTE. -- INT. 6 OTR. C.C.ASPPROMAC DON MANUEL AREQUIPA - AREQUIPA - AREQUIPA			6
412	PROVEEDOR	20559135284	SOLUCIONES INGENIERIA & CONSULTORIA, SEGURIDAD & AMBIENTE SOCIEDAD ANONIMA CERRADA	AV. LIMA NRO. 116 PT PACHACUTEC VIEJO (AL FRENTE COLEGIO CALIENES) AREQUIPA - AREQUIPA - CERRO COLORADO			6
413	PROVEEDOR	20558080745	SOLUCIONES INTEGRALES DE LIMPIEZA SOCIEDAD ANONIMA CERRADA-SINTEGLI SAC	CAL.CALLE GRANDE NRO. 101 PT. SEÑOR DE LA CAÑA AREQUIPA - AREQUIPA - YANAHUARA	980788577	ventas@sintegli.com	6
414	PROVEEDOR	20121264251	SPORT COQUITO E.I.R.L.	CAL.PIZARRO NRO. 410 INT. 211 AREQUIPA - AREQUIPA - AREQUIPA			6
415	PROVEEDOR	20434889708	SURTIDORA FERRETERA E.I.R.L.	AV. JESUS NRO. 298 INT. 268 C.C.LAS MALVINAS (2DO.PISO) AREQUIPA - AREQUIPA - AREQUIPA			6
416	PROVEEDOR	20609688395	TABLECENTRO GOLDEN OAK S.A.C.	AV. JESUS KM. 322 (A UNA CUADRA DE LAS MALVINAS) AREQUIPA - AREQUIPA - AREQUIPA	982 315 723	admin@facturaloaqp.pe	6
417	PROVEEDOR	20601488800	TABLEROS & DISEÑOS AMERICA E.I.R.L.	AV. JESUS NRO. 324 (PRIMER PISO) AREQUIPA - AREQUIPA - AREQUIPA			6
418	PROVEEDOR	20370716685	TABLESUR S.A.C.	CAL.ELIAS AGUIRRE NRO. 628 AREQUIPA - AREQUIPA - MARIANO MELGAR	054 453 869		6
419	PROVEEDOR	20100049181	TAI LOY S.A.	JR. MARIANO ODICIO NRO. 153 URB. MIRAFLORES (MZ L, LOTE 144, SUB LOTE A) LIMA - LIMA - SURQUILLO		www.tailoy.com.pe	6
420	PROVEEDOR	20603341504	TALITA KUMI DISTRIBUIDORA Y CONFECCION S.A.C.	AV. JESUS NRO. 298 INT. 138 CERCADO (CENTRO COMERCIAL LAS MALVINAS 1ER PISO) AREQUIPA - AREQUIPA - AREQUIPA			6
421	PROVEEDOR	20562982745	TECNICOM SOLUCIONES Y DATOS EIRL	CAL. PORTA 170 COM. SAN MIGUEL DE MIRAFLORES INT. 511 MIRAFLORES - LIMA - LIMA	01 644-9000 anexo 105	adm@tecnicom.pe	6
422	PROVEEDOR	10238355082	TEJADA CARRASCO DULIA ANGELICA	AV. BRAHAM VALDELOMAR URB. SANTA MONICA MZA. B LOTE. 6 CERCA AV DE LA CULTURA WANCHAQ - CUSCO - CUSCO	984 708 443		6
423	PROVEEDOR	20607225231	TELAS EL ENCANTO E.I.R.L.	CAL. SAN CAMILO 231 URB. CERCADO, AREQUIPA - AREQUIPA - AREQUIPA			6
424	PROVEEDOR	20112273922	TIENDAS DEL MEJORAMIENTO DEL HOGAR S.A.	AV. ANGAMOS ESTE NRO. 1805 INT. 2 (OFICINA 2) LIMA - LIMA - SURQUILLO		www.sodimac.com.pe	6
425	PROVEEDOR	20493020618	TIENDAS PERUANAS SA	AV. AVIACION NRO. 2405 URB. SAN BORJA (PISO 7) LIMA - LIMA - SAN BORJA			6
426	PROVEEDOR	20337564373	TIENDAS POR DEPARTAMENTO RIPLEY S.A.C.	AV. LAS BEGONIAS NRO. 545 URB. JARDIN LIMA - LIMA - SAN ISIDRO	01 611 5959		6
427	PROVEEDOR	20600467124	TIENDAS SUPERPET SAC.	URB. CORAZON DE MARIA AV. PORONGOCHE 500 LOCAL N.LF-07 AREQUIPA-AREQUIPA	01 641 6464		6
428	PROVEEDOR	20601869994	TODO FANTASIA EMPRESA INDIVIDUAL DE RESPONSABILIDAD LIMITADA - TODO FANTASIA E.I.R.L.	CAL.PIEROLA NRO. 407 INT. 1 (FRENTE AL MERCADO SAN CAMILO) AREQUIPA - AREQUIPA - AREQUIPA			6
429	PROVEEDOR	20611044209	TOP SECRET WALTHER E.I.R.L.	NRO. S/N INT. V54 OTR. C.C. LA ISLA AREQUIPA - AREQUIPA - JOSE LUIS BUSTAMANTE Y RIVERO	990795188	top.secretwalther@gmail.com	6
430	PROVEEDOR	20613520857	TOPOGRAFIA INGENIERIA Y SANEAMIENTO FISICO LEGAL DE PREDIOS L & N S.A.C.	MZA. A LOTE. 9 U.V. LOS RADIOLES (PROMUVI-SAN ANTONIO) MOQUEGUA - MARISCAL NIETO - SAN ANTONIO	954 418 282		6
431	PROVEEDOR	10469233125	TORRES JCUNO MARY CARMEN	AV. JESUS N° 100 INT 1CC DON MANUEL SECTOR 7 AREQUIPA	989 959 177	ventas@gmail.com	6
432	PROVEEDOR	10729081065	TORRES MOLINA JORGE ELVIS	AV. INDUSTRIAL 301 URB. APIMA A 3 CUADRAS DEL GRIFO PAUCARPATA - AREQUIPA - AREQUIPA	937 627 042		6
433	PROVEEDOR	20455447888	TRADE SANDDER GROUP S.A.C.	MZA. B LOTE. 4 ASOC.PARQUE INDUSTRIAL RIO SECO AREQUIPA - AREQUIPA - CERRO COLORADO		www.tradesandder.com	6
434	PROVEEDOR	10720051520	TTACCA HUALLA WILL ELEANOR	CAL. MAX ULLE N°5 SAN FRANCISCO DE ASIS AREQUIPA - MARIANO MELGAR			6
435	PROVEEDOR	20211614545	UNIVERSIDAD PERUANA DE CIENCIAS APLICADAS S.A.C.	AV. ALONSO DE MOLINA NRO. 1611 URB. LIMA POLO AND HUNT CLUB (AV.PRIMAVERA 2390) LIMA - LIMA - SANTIAGO DE SURCO	610-5030	https://www.upc.edu.pe/	6
436	PROVEEDOR	10295815162	VALDERRAMA SANTANA MAURICIO RUBEN	Urb. AZORES 1 F-14DPTO. 201 CERRO COLORADO AREQUIPA	986 382 255	mvalderramatim@hotmail.com	6
437	PROVEEDOR	10295946950	VASQUEZ BELLIDO CESAR ERNESTO	PJ. HUASCAR NRO. 308 URB. LOS GUINDOS AREQUIPA AREQUIPA CAYMA			6
438	PROVEEDOR	10731171705	VEGA SILVA ROBERT ALEXIS			rs.robertsoftware@gmail.com	6
439	PROVEEDOR	10296919379	VELA ARBILDO WILSON HUMBERTO	AV. PARRA NRO. 159 AREQUIPA - AREQUIPA - AREQUIPA	054 222 237		6
440	PROVEEDOR	10406222506	VELASQUEZ SONCO ADOLFO SIMON	AV. PARIS 414 PUERTA DERECHA 1CDRA. ANTES DE COMISARIA JACOBO HUNTER - AREQUIPA - AREQUIPA		Adolfovelasquez2012@gmail.com	6
441	PROVEEDOR	10044157816	VERA KIHIEN MARIA ISABEL GUISELLE	CALLE MOQUEGUA N772 MOQUEGUA - MARISCAL NIETO - MOQUEGUA		notariaveramoquegua@gmail.com	6
442	PROVEEDOR	20612793299	VET ALCO S.A.C.	----SN MZA. H LOTE. 2 URB. VALENCIA (PARQUE DE AVIÓN AL COSTADO) AREQUIPA - AREQUIPA - YANAHUARA			6
443	PROVEEDOR	10456930234	VICTOR JESUS LUQUE FEBRES	ZONA C MZA. M LOTE. 7 ASC.RAFAEL BELAUNDE D. AREQUIPA AREQUIPA CAYMA	457172		6
444	PROVEEDOR	20605854908	VIDRIERIA CAMERD E.I.R.L.	AV. EJERCITO NRO. 1027 AREQUIPA - AREQUIPA - CAYMA			6
445	PROVEEDOR	20601762944	VIERDES GRASS SOCIEDAD ANONIMA CERRADA - VIERDES GRASS S.A.C.	AV. FERNANDINI NRO. 142 (A UN COSTADO DEL RESTAURANTE KUIS KUIS) AREQUIPA - AREQUIPA - SACHACA	984 420 036		6
446	PROVEEDOR	10434905759	VILLANUEVA CRUZ LISBERTS IVETTE	AV. RICARDO PALMA 312 URB. CALIFORNIA A 2 CDRS ANTES DEL BADEN PAUCARPATA - AREQUIPA -AREQUIPA	984 850 217		6
447	PROVEEDOR	10255863296	VILLAVICENCIO CARDENAS MIGUEL ELIAS	AV. EJERCITO 307 INT. 104 YANAHUARA-AREQUIPA-AREQUIPA			6
448	PROVEEDOR	20454903600	VIPE TOURS E.I.R.L	CAL. 28 DE JULIO 230 URB. CERCADO , AREQUIPA , AREQUIPA - AREQUIPA	958 200 412	vipetours@gmail.com	6
449	PROVEEDOR	20455841608	VMH SEGURIDAD E IMPLEMENTOS INDUSTRIALES E.I.R.L	AV. JESUS NRO. 100 OTR. C.C. ASPROMAC DON MANUEL (STAND 4 CON CODIGO 360 SECTOR 2 MZ L) AREQUIPA - AREQUIPA - AREQUIPA	951 545 970		6
450	PROVEEDOR	20455029377	Y & J ELECTRICIDAD E ILUMINACION E.I.R.L.	AV. JESUS NRO. 100 INT. 5 (CENTRO COMERCIAL DIVINO JESUS) AREQUIPA - AREQUIPA - AREQUIPA			6
451	PROVEEDOR	10486858902	YANARICO COLQUEHUANCA GRACY MELANY	CALLE MANUEL MUÑOZ NAJAR N°522 MIRAFLORES- AREQUIPA			6
452	PROVEEDOR	10406397233	YANARICO DIAZ VICTOR HUGO	P.J. NUEVO ARENAL F 4 PASANDO COLEG. LOPEZ DE REMAÑA 0.5KM - DEAN VALDIVIA - ISLAY - AREQUIPA			6
453	PROVEEDOR	10756695342	YAURI SUCA DARIO	CAL. TAHUAYCANI 121 SACHACA-AREQUIPA AREQUIPA			6
454	PROVEEDOR	20614616467	YOLIS MEDICOS E.I.R.L.	CAL.PERU NRO. 308 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA			6
455	PROVEEDOR	10728019901	ZAPANA CANAZA KAREN ELIZABETH	CALLE SAN CAMILO INT 19 OTR. MERCADO SAN CAMILO AREQUIPA - AREQUIPA - AREQUIPA			6
456	PROVEEDOR	10420276970	ZEGARRA SALGUERO JOHANNA ROSA	CALLE PERU 308 AREQUIPA - AREQUIPA - AREQUIPA			6
457	PROVEEDOR	10715816615	ZEVALLOS CASTILLA ANTHONY GEANLUKA	MZA. H LOTE. 8 URB. LA COLONIAL AREQUIPA-AREQUIPA-PAUCARPATA			6
458	PROVEEDOR	20456058842	ZONA TUNING EIRL	CAL.TENIENTE FERRE NRO. 324 INT. B AREQUIPA - AREQUIPA - MIRAFLORES	054 232648	zona_tuninggaqp@hotmail.com	6
459	PROVEEDOR	10440503476	ZUMARAN NECOCHEA NADYA ESPERANZA	LAS GARDENIAS NRO. 108 VALLE CHILI SEC. SAN JERO AREQUIPA AREQUIPA JACOBO HUNTER	958 199 760		6
460	PROVEEDOR	10046533394	CUYO SERGO MARIBEL HAYDEE	CALLE SANTO DOMINGO N° 224 CERCADO - AREQUIPA - AREQUIPA			6
461	PROVEEDOR	20600340108	GRUPO RPG SAC.	CAL.BERLIN NRO. 330 URB. SANTA ROSA (A 2 CDRAS DE TEMPLO DE SANTA ROSA) AREQUIPA - AREQUIPA - MARIANO MELGAR	950 309 870	administracion@gruporpgsac.com	6
462	PROVEEDOR	10408416341	ROSAS PARADA FREDDY MOISES HERBERT	AV. PORONGOCHE 508 A.H. EL MORAL JOSE LUIS BUSTAMANTE Y RIVERO - AREQUIPA - AREQUIPA			6
463	PROVEEDOR	20455492913	COMERCIAL YNCAELCEDRO E.I.R.L.	AV. TUPAC AMARU 806 MZA. X LOTE. 4 P.J. CAMPO DE MARTE ZON B AREQUIPA - AREQUIPA - PAUCARPATA			6
464	PROVEEDOR	15610891222	ECHEVARRIA GONZALEZ EDGAR ALFONSO	PT MIRAFLORES SECCION 1 MZA. B1 LOTE 9 MIRAFLORES AREQUIPA - AREQUIPA	984 208 884	avisofullcolor@gmail.com	6
465	PROVEEDOR	20609649870	LAPTOPS Y COMPUTADORAS AQP EIRL	CAL.OCTAVIO MUÑOZ NAJAR NRO. 223 INT. 116 OTR. C.C. COMPUPLAZA	904 310 045		6
466	PROVEEDOR	10308345811	MONTALVO CARRERA JUAN CARLOS	AV. JHON KENNEDY 112 MOLLENDO - ISLAY - AREQUIPA	935 733 641		6
467	PROVEEDOR	20608584219	HELIO'S IMPORT E.I.R.L.	AV. PROLONGACION PASEO DE LA REPUBLICA NRO. 6941 DPTO. 804 RES. PASEO DE LA REPUBLICA (OFICINA) LIMA - LIMA - SANTIAGO DE SURCO			6
468	PROVEEDOR	10296380089	MENDOZA VILCA JESUS PAUL	PJ. JOSE SANTOS CHOCANO N° 211 JACOBO HUNTER AREQUIPA - AREQUIPA	978 925 106		6
469	PROVEEDOR	20498511547	PUMA DE LA TORRE EXTINTORES EIRL.	CALLE MELGAR 425 CERCADO AREQUIPA - AREQUIPA	959 767 359	info@extintorespdt.com	6
470	PROVEEDOR	10718415638	QUISPE MAMANI ELIZABETH VALERIA	AVIS VILLA RAMON CASTILLA MZA. F LOTE 2 COCACHACRA ISLAY - AREQUIPA	974 027 905		6
155	PROVEEDOR	10762607030	EZPINOZA LOPEZ BORIS HIGOR	AGUSTO GIRALDI AREQUIPA - AREQUIPA SANTA RITA DE SIGUAS	921 126 194	boris_lopez_456@hotmail.com	6
472	PROVEEDOR	20601315051	MALL AVENTURA S.A	JIRON MINERNIA 122 PISO 10 - SANTA ANITA - LIMA - LIMA	981 309 934	alvaro.surez@aventura-adm.com	6
473	PROVEEDOR	20214224101	EXTINGUIDORES DEL SUR S.R.LTDA.	CAL.PIZARRO NRO. 113B AREQUIPA - AREQUIPA - AREQUIPA	959 653 120	exsur@yahoo.es	6
474	PROVEEDOR	20539391471	DISCOMIN PERU E.I.R.L.	CAL.FRANCISCO MOSTAJO NRO. 101 INT. A-2 URB. SALAVERRY AREQUIPA - AREQUIPA - JACOBO HUNTER	054-761361	ventas@discominperu.com	6
475	PROVEEDOR	10451133409	VENTURA SANCHEZ RULLY	ASOC. FERIAL SIGLO XX GRAN PLATAFORMA A.A. CACERES PTA. N° 10 II BLOCK, STAND 870-871 JOSE LUIS BUSTAMANTE Y RIVERO AREQUIPA - AREQUIPA	986 072 305		6
476	PROVEEDOR	20614501929	MOLCAM MULTI E.I.R.L.	AV. PORONGOCHE NRO. 405A AREQUIPA - AREQUIPA - JOSE LUIS BUSTAMANTE Y RIVERO			6
477	PROVEEDOR	20610668799	CORPORACION MELASUR E.I.R.L.	PJ. CHORRILLOS MZA. B LOTE. 113 AREQUIPA - AREQUIPA - MIRAFLORES			6
478	PROVEEDOR	10293075650	FERRETERIA V. DE COPACABANA	CAL. PIZARRO 417 DPTO. 3 AREQUIPA - AREQUIPA - AREQUIPA			6
479	PROVEEDOR	20602743960	CADENA DE COMERCIO PERU S.A.C.	JR. EL POLO NRO. 401 URB. EL DERBY (PISO 8) LIMA - LIMA - SANTIAGO DE SURCO		https://www.oxxo.pe	6
480	TRABAJADOR	42928504	ARENAS ALVAREZ FERNANDO JAVIER				1
481	TRABAJADOR	43508426	ALEGRE LOAYZA PAUL RAFAEL				1
482	TRABAJADOR	47109289	BARRIOS ALMONTE RENATO MAYKEI				1
483	TRABAJADOR	48198299	BERROCAL LOPEZ JHOSSELYN LUCERO				1
484	TRABAJADOR	72109995	CACERES GRANADOS JUANITA MICAELA				1
485	TRABAJADOR	29672998	CAMPANA MARTINEZ JORGE OMAR				1
486	TRABAJADOR	41401005	COSTILLA GUANILO CINTYA MABEL				1
487	TRABAJADOR	29715246	CUADROS RODRIGUEZ PAOLA MICHELE				1
488	TRABAJADOR	74308595	CHIARA CHAUCCA RUZMIRI				1
489	TRABAJADOR	71406331	CUCHO MERCADO DELFORD JAMES				1
490	TRABAJADOR	70304770	DAZA DE LA CUBA RAUL FERNANDO				1
491	TRABAJADOR	70981267	DELGADO MENDOZA CAMILO ANDRE				1
492	TRABAJADOR	76614755	DIAZ MEDINA SOLANCH NICOL				1
493	TRABAJADOR	44245545	ESCALANTE MUÑOZ LUIS ANGEL				1
494	TRABAJADOR	40441311	FLORES PAUCAR SANDRA FORTUNATA				1
495	TRABAJADOR	70428466	FLORES TICONA YANELA YANIRA				1
496	TRABAJADOR	40195192	GAMERO DEL CARPIO FABIOLA				1
497	TRABAJADOR	71814514	GOMEZ TUERO JUDITH				1
498	TRABAJADOR	47385700	GONZALES MORALES BRENDA BRITZAIDA				1
499	TRABAJADOR	47147612	GUTIERREZ GOYZUETA MARIA CAROLINA				1
500	TRABAJADOR	74830203	GUTIERREZ SURCO SHALMY KHARELIN				1
501	TRABAJADOR	73481188	HAQQUEHUA SORIA SOLEDAD EMPERATRIZ				1
502	TRABAJADOR	47519374	HUARICACHA CONDORI EFRAIN				1
503	TRABAJADOR	71331319	HUILLCA ÑAHUI ANA MARIA				1
504	TRABAJADOR	29732837	LAUREANO ORIHUELA ANNELIESSE				1
505	TRABAJADOR	71462886	LECAROS ZEGARRA FLORANGEL DEL SOCORRO				1
506	TRABAJADOR	47995270	LEGARDA GOMEZ BARBARA LUCERO				1
507	TRABAJADOR	46830113	LOAYZA VALDIVIA LIZBETH CAROLINA				1
508	TRABAJADOR	70788381	LOPEZ SANCHEZ JHONATAN				1
509	TRABAJADOR	45018688	MACEDO TICONA LIZBETH				1
510	TRABAJADOR	72812454	MEDINA VIZCARDO GABRIELA REBECA				1
511	TRABAJADOR	72302895	MENDOZA CASTRO KEYLA ESTHER				1
512	TRABAJADOR	40517183	MONTES ANCO ANA				1
513	TRABAJADOR	45861889	MORALES DIAZ VINCENT JORDANO				1
514	TRABAJADOR	28251531	MORALES MUCHA LOURDES				1
515	TRABAJADOR	29683127	MUÑOZ SANTOS LILY LUCIA				1
516	TRABAJADOR	23985521	OLIVERA VASQUEZ RODOLFO				1
517	TRABAJADOR	45732452	PALMA BONILLA DIEGO ARMANDO				1
518	TRABAJADOR	48040457	PONCE ZAICO ANTHONY PIERRE				1
519	TRABAJADOR	46318814	QUISPE ATAJO JUAN VICTOR				1
520	TRABAJADOR	41346181	QUISPE QUIZA CARMEN LIZBETH				1
521	TRABAJADOR	43327154	RAMIREZ AGUILAR JORGE LUIS				1
522	TRABAJADOR	74532689	RAMOS VILLAFUERTE ESTRELLA SADAI				1
523	TRABAJADOR	72605752	RODRIGUEZ LUQUE LUIS GUSTAVO				1
524	TRABAJADOR	70479262	RODRIGUEZ MANZUR SEBASTIAN				1
525	TRABAJADOR	72176321	SEGOVIA PASTOR LUZDEYLETH THALIA				1
526	TRABAJADOR	70417296	TACCA VARGAS ANA CLAUDIA				1
527	TRABAJADOR	47352481	TAPIA FLORES ELANY OLGA				1
528	TRABAJADOR	73276223	TORREBLANCA PINTO DAYANA MILAGROS				1
529	TRABAJADOR	73186175	VALDIVIA PINTO ERALDO JAIR				1
530	TRABAJADOR	73063390	VASQUEZ CONDORI EMMA JUDITH				1
531	TRABAJADOR	72186379	VELÁSQUEZ TRUJILLO BRANDON				1
532	TRABAJADOR	47628064	VILCA JOVE ROSSMARY MADELEY				1
533	TRABAJADOR	42026320	ZAPANA CARI CLAUDIA RUTH				1
534	TRABAJADOR	71525929	CANCHARI CONDORI ARAMIS BRADLEY				1
538	PROVEEDOR	20600028414	CORPORACION E INVERSIONES FERJEDH S.A.C.	MLC.ZOLEZZI ESQ.CASTILLA NRO. 101 (FRENTO OVALO MCAL.CASTILLA) AREQUIPA - AREQUIPA - MARIANO MELGAR	988881018	coifer_sac@outlook.com	6
539	PROVEEDOR	10296056150	LIZBETH TRADICIONES Y COSTUMBRES	AV.SIGLO XX NRO 140A INT.13 URB. CERCADO	935 391 974		6
540	PROVEEDOR	20455402604	PARTY PARTY PIÑATERIA	NICOLAS DE PIEROLA 331 CERCADO-AREQUIPA	959 713 357		6
541	PROVEEDOR	20605698248	COSBEN S.A.C.	AV.SANTA FORTUNAA MZA. N5 LOTE.4			6
542	PROVEEDOR	20600999045	FERRETERIA KALU E.I.R.L.	CAL. PIZARRO 409 C.C. EL TRIUNFO DPTO. 101A C.C EL TRIUNFA TIENDA A LA CALLE			6
543	PROVEEDOR	10763021713	AYLLON CASIMIRO SHARELLY MILAGROS	AV. LA PAZ NRO 314 MOQUEGUA - MARISCAL NIETO	902 814 052		6
544	PROVEEDOR	20558045915	FERRETERÍA Y PINTURAS SANTA RITA S.A.C.	AV. MARISCAL CASTILLA NRO. 633 AREQUIPA - AREQUIPA - MIRAFLORES			6
545	PROVEEDOR	20603479310	DISTRIBUCIONES ZOLEZZI S.R.L. - DISZOL S.R.L.	 MLC.SOLEZZI NRO. 169 URB. PT MARIANO MELGAR AREQUIPA - AREQUIPA - MARIANO MELGAR			6
546	PROVEEDOR	10414104920	ALEJO QUEA JUAN PEDRO - FERRILUX	LOPEZ ALBUJAR II ETAPA MZA A LOTE 3 AV. SAN ANTONIO DE PADUA	932 512 004		6
547	PROVEEDOR	20498616217	DISTRIBUCIONES Y SERVICIOS SANTOS EIRL.	CAL.VIRGEN DEL PILAR NRO. 105 INT. 135 C.C. ASPYME (FRENTE AL OVALO DE MARISCAL CASTILLA) AREQUIPA - AREQUIPA - AREQUIPA	959 533 238	ferreteria_santos@outlook.com	6
548	PROVEEDOR	20215528791	INVERSIONES CYS S.A. DECOCENTER	AV. LA MOLINA NRO. 473 ATE LIMA - LIMA \t\t\t	992 910 571\t		6
549	PROVEEDOR	20603010885	J & B DATA SYSTEMS E.I.R.L	CAL.OCTAVIO MUÑOZ NAJAR NRO. 238 INT. A URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA	988 118 810		6
550	PROVEEDOR	20456002111	FERRETERIA Y DISTRIBUCIONES J. FLORES E.I.R.L.	PJ. SANTA CATALINA NRO. 101A (IN.129, ASC.PYME 4 DE JULIO, ESQ V.PILAR) AREQUIPA - AREQUIPA - AREQUIPA			6
551	PROVEEDOR	20602569668	ALI & JOTA ELECTRONIC EMPRESA INDIVIDUAL DE RESPONSABILIDAD LIMITADA	CAL.PIZARRO NRO. 337 INT. D104 AREQUIPA - AREQUIPA - AREQUIPA	987 787 984	alicia_aqp@hotmail.com	6
552	PROVEEDOR	20611362634	CERAMICA RONCAL E.I.R.L.	AV. JESUS NRO. 124 URB. CERCADO DE MARIANO MELGAR AREQUIPA - AREQUIPA - AREQUIPA	932 654 088		6
553	PROVEEDOR	20611341301	CONSORCIO FERRETERO ALTO DE LA LUNA S.A.C.\t\t\t	CAL.ALTO DE LA LUNA NRO. 210 URB. CERCADO AREQUIPA - AREQUIPA - AREQUIPA\t\t\t	935 777 341\t	consorcioaf.adll@gmail.com	6
554	PROVEEDOR	20454317468\t\t\t	ESTRONGER E.I.R.L.\t\t\t	PJ. SANTA CATALINA NRO. 119 AREQUIPA - AREQUIPA - AREQUIPA\t\t\t	972 947 247\t		6
555	PROVEEDOR	20611665815	SAYWITE EPOXICOS S.A.C. - SAYEPOX S.A.C.	MZA. G LOTE. 21 12 DE OCTUBRE AREQUIPA - AREQUIPA - CERRO COLORADO	994 326 124	ventas@saywitesac.com	6
556	TRABAJADOR	29413610	LILIANA CECILIA OSORIO BALLON DE LUNA		977225051		1
557	PROVEEDOR	10487997205\t\t\t	TICONA SONCCO FREDY ALAN\t\t\t	PASAJE SANTA CATALINA N° 101 INT.6 - C.C DIVINO JESUS - AREQUIPA-AREQUIPA\t\t\t			6
558	PROVEEDOR	10416130944\t\t\t	OJEDA ROMERO JOSE ALFREDO\t\t\t	AV.QUIROZ N° 123 URB MARIA ISABEL AREQUIPA AREQUIPA AREQUIPA\t\t\t	964 583 376\t		6
559	PROVEEDOR	10296919379\t\t\t	VELA ARBILDO WILSON HUMBERTO\t\t\t	AV. PARRA NRO. 159 AREQUIPA - AREQUIPA - AREQUIPA\t\t\t	959 628 184\t		6
560	TRABAJADOR	46226828	CORDOVA CHIRINOS DIEGO GABRIEL				6
561	PROVEEDOR	10296355556	LAURA VILCA LUZ MARINA	CAL. ALTO DE LA LUNA 323 B URB. CERCADO			6
562	PROVEEDOR	10418013732	MEDINA CASILLAS SHIRLEY LORENA	AV. AVIACION VILLA ALTA ZAMACOLA KM 7 EDIFICIO LAJAS AREQUIPA			6
563	PROVEEDOR	10309601152	ORE ALMORA NICANOR	AV. AVIACION 119F P-T ZAMACOLA			6
564	PROVEEDOR	20600296311\t\t\t	INMERSUR COMPRA Y SERVICIOS S.R.L.\t\t\t	VIRGEN DEL PILAR S/N MZA. MZ-F C.C.DON MANUEL SECT.5,PTA.6, PJE.6 (POR EL OVALO MARISCAL CASTILLA) AREQUIPA - AREQUIPA - AREQUIPA\t\t\t			6
565	PROVEEDOR	20448121691	PAMER PERU S.A.C.	AV. MARISCAL CASTILLA NRO. 734 MARIANO MELGAR - AREQUIPA- AREQUIPA	963 900 437	ventas@pamerperu.com	6
566	PROVEEDOR	20614379635	CENTRO DE MATIZADOS JEYKO S.R.L.	AV. MARISCAL RAMON CASTILLA NRO. 701 URB. CERCADO DE MARIANO MELGAR AREQUIPA - AREQUIPA - MARIANO MELGAR			6
567	PROVEEDOR	10294260043	FERRETERIA MARIA CECILIA CC. DON MANUEL 	AV. JESUS N° 100 AREQUIPA - AREQUIPA - AREQUIPA 	985 601 114		6
568	TRABAJADOR	45696470	AROQUIPA ALVAREZ MARITZA TERESA		944243189		6
569	PROVEEDOR	20608585649\t\t\t	DAVICAM JUNIORS SOCIEDAD ANONIMA CERRADA\t\t\t	PRO.MICAELA BASTIDAS NRO. SN SEC. LA CANOA AREQUIPA - ISLAY - PUNTA DE BOMBON\t\t\t			6
570	PROVEEDOR	20498688552\t\t\t	DISTRIBUCIONES JAVIER E.I.R.L.\t\t\t	CAL.VIRGEN DEL PILAR NRO. 105 INT. 113 AREQUIPA - AREQUIPA - AREQUIPA\t\t\t	959 887 500\t		6
571	PROVEEDOR	20455272808\t\t\t	ACEROS DEL SUR S.A.C.\t\t\t	AV. LIMA NRO. 114A (2 CDR AV JESUS_FRENTE ACEROS COMERCIALES) AREQUIPA - AREQUIPA - MARIANO MELGAR\t\t\t	945 152 776\t		6
572	PROVEEDOR	20455175438\t\t\t	HIDROTECNOLOGIA S.R.L.\t\t\t	CAL.MANUEL MUÑOZ NAJAR NRO. 242 INT. LT.1 (A MEDIA CUADRA DE LA AV. LA PAZ) AREQUIPA - AREQUIPA - AREQUIPA\t\t\t	993 715 810\t	logistica@hidro-tecnologia.com	6
573	TRABAJADOR	70604474	SOLANGE NADESSHA VASQUEZ ISASI				6
574	PROVEEDOR	20455161135\t\t\t	DISTRIBUCIÓN DE MATERIALES Y ACABADOS DE CONSTRUCCIÓN DIMACO S.A.C.\t\t\t	CAL.BONIFAZ NRO. 108 URB. MARIA ISABEL AREQUIPA - AREQUIPA - AREQUIPA\t\t\t	990 004 957\t	lcalizaya@dimacoaqp.com	6
\.


--
-- TOC entry 5242 (class 0 OID 17596)
-- Dependencies: 252
-- Data for Name: tipos_comprobante; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tipos_comprobante (id, codigo_sunat, nombre) FROM stdin;
1	01	FACTURA
2	03	BOLETA
3	09	GUÍA REMISIÓN
4	12	TICKET
5	00	OTROS
54	13	REQUERIMIENTO
\.


--
-- TOC entry 5212 (class 0 OID 17229)
-- Dependencies: 222
-- Data for Name: tipos_existencia; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tipos_existencia (id, codigo_sunat, nombre) FROM stdin;
12	06	UTILES DE ESCRITORIO
38	07	ACTIVOS
95	09	QUIMICOS
97	11	UTILES DE MARKETING
98	12	OTROS
459	13	UTILES DE LIMPIEZA
460	14	HERRAMIENTAS Y FERRETERÍA
461	15	PLOMERÍA Y SANITARIO
462	16	SEGURIDAD INDUSTRIAL
463	17	ELECTRICIDAD E ILUMINACIÓN
464	18	PINTURAS, ADHESIVOS Y QUÍMICOS
600	19	PROYECTOS
601	20	INVENTARIO GRECIA
602	21	INFORMÁTICA O IT
603	22	UTILES DE ESCRITORIO
604	01	MERCADERIA
605	02	PRODUCTO TERMINADO
606	03	MATERIA PRIMA
607	04	ENVASES Y EMBALAJES
608	05	SUMINISTROS DIVERSOS
\.


--
-- TOC entry 5244 (class 0 OID 17654)
-- Dependencies: 254
-- Data for Name: tipos_operacion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tipos_operacion (id, codigo_sunat, nombre, tipo_movimiento) FROM stdin;
1	02	COMPRA	ENTRADA
2	01	VENTA	SALIDA
3	16	SALDO INICIAL	ENTRADA
4	05	DEVOLUCIÓN RECIBIDA	ENTRADA
5	06	DEVOLUCIÓN ENTREGADA	SALIDA
6	07	ENTRADAS	ENTRADA
7	08	SALIDAS	SALIDA
8	99	AJUSTE / OTROS	AJUSTE
\.


--
-- TOC entry 5216 (class 0 OID 17263)
-- Dependencies: 226
-- Data for Name: tipos_tercero; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tipos_tercero (id, nombre) FROM stdin;
1	CLIENTE
2	PROVEEDOR
5	TRABAJADOR
\.


--
-- TOC entry 5210 (class 0 OID 17216)
-- Dependencies: 220
-- Data for Name: unidades_medida; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.unidades_medida (id, nombre) FROM stdin;
3	LITRO
4	CAJA
85	UND
127	PQT
2366	KG.
2855	GAL
2860	LT.
3228	MTR
3279	UNIDAD
3280	KG
\.


--
-- TOC entry 5238 (class 0 OID 17558)
-- Dependencies: 248
-- Data for Name: usuario_roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuario_roles (usuario_id, rol_id) FROM stdin;
1	1
2	2
3	4
4	4
\.


--
-- TOC entry 5232 (class 0 OID 17497)
-- Dependencies: 242
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuarios (id, nombre, email, password_hash, activo, creado_en, ultimo_login) FROM stdin;
1	Administrador	admin@kardex.com	$2b$10$kYGNk2zkSVJ4QOaDssiWC.niPebuh6sR5GEGGYOnXbdeaj00fVJpq	t	2026-05-06 23:42:30.080065	2026-12-07 10:05:25.236452
4	Juan Quispe	logistica@palmadelrioinmobiliaria.org	$2b$10$guR6EXHSHjELrC62FzHB7usRM4ZOGunwLuwpx5EJJfGlFnk5Bispy	t	2026-05-20 14:34:32.126791	2026-12-10 17:38:26.927535
\.


--
-- TOC entry 5267 (class 0 OID 0)
-- Dependencies: 235
-- Name: areas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.areas_id_seq', 12, true);


--
-- TOC entry 5268 (class 0 OID 0)
-- Dependencies: 239
-- Name: centros_costo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.centros_costo_id_seq', 167, true);


--
-- TOC entry 5269 (class 0 OID 0)
-- Dependencies: 233
-- Name: kardex_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.kardex_id_seq', 1428, true);


--
-- TOC entry 5270 (class 0 OID 0)
-- Dependencies: 229
-- Name: movimientos_cabecera_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.movimientos_cabecera_id_seq', 308, true);


--
-- TOC entry 5271 (class 0 OID 0)
-- Dependencies: 231
-- Name: movimientos_detalle_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.movimientos_detalle_id_seq', 1487, true);


--
-- TOC entry 5272 (class 0 OID 0)
-- Dependencies: 245
-- Name: permisos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.permisos_id_seq', 2886, true);


--
-- TOC entry 5273 (class 0 OID 0)
-- Dependencies: 223
-- Name: productos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.productos_id_seq', 1595, true);


--
-- TOC entry 5274 (class 0 OID 0)
-- Dependencies: 237
-- Name: proyectos_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.proyectos_id_seq', 11, true);


--
-- TOC entry 5275 (class 0 OID 0)
-- Dependencies: 249
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.refresh_tokens_id_seq', 536, true);


--
-- TOC entry 5276 (class 0 OID 0)
-- Dependencies: 243
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 444, true);


--
-- TOC entry 5277 (class 0 OID 0)
-- Dependencies: 227
-- Name: terceros_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.terceros_id_seq', 574, true);


--
-- TOC entry 5278 (class 0 OID 0)
-- Dependencies: 251
-- Name: tipos_comprobante_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tipos_comprobante_id_seq', 562, true);


--
-- TOC entry 5279 (class 0 OID 0)
-- Dependencies: 221
-- Name: tipos_existencia_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tipos_existencia_id_seq', 628, true);


--
-- TOC entry 5280 (class 0 OID 0)
-- Dependencies: 253
-- Name: tipos_operacion_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tipos_operacion_id_seq', 808, true);


--
-- TOC entry 5281 (class 0 OID 0)
-- Dependencies: 225
-- Name: tipos_tercero_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tipos_tercero_id_seq', 2955, true);


--
-- TOC entry 5282 (class 0 OID 0)
-- Dependencies: 219
-- Name: unidades_medida_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.unidades_medida_id_seq', 3298, true);


--
-- TOC entry 5283 (class 0 OID 0)
-- Dependencies: 241
-- Name: usuarios_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuarios_id_seq', 4, true);


--
-- TOC entry 5007 (class 2606 OID 17376)
-- Name: areas areas_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.areas
    ADD CONSTRAINT areas_nombre_key UNIQUE (nombre);


--
-- TOC entry 5009 (class 2606 OID 17374)
-- Name: areas areas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.areas
    ADD CONSTRAINT areas_pkey PRIMARY KEY (id);


--
-- TOC entry 5015 (class 2606 OID 17404)
-- Name: centros_costo centros_costo_codigo_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.centros_costo
    ADD CONSTRAINT centros_costo_codigo_key UNIQUE (codigo);


--
-- TOC entry 5017 (class 2606 OID 17402)
-- Name: centros_costo centros_costo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.centros_costo
    ADD CONSTRAINT centros_costo_pkey PRIMARY KEY (id);


--
-- TOC entry 5005 (class 2606 OID 17353)
-- Name: kardex kardex_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kardex
    ADD CONSTRAINT kardex_pkey PRIMARY KEY (id);


--
-- TOC entry 5001 (class 2606 OID 17306)
-- Name: movimientos_cabecera movimientos_cabecera_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_cabecera
    ADD CONSTRAINT movimientos_cabecera_pkey PRIMARY KEY (id);


--
-- TOC entry 5003 (class 2606 OID 17325)
-- Name: movimientos_detalle movimientos_detalle_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_detalle
    ADD CONSTRAINT movimientos_detalle_pkey PRIMARY KEY (id);


--
-- TOC entry 5027 (class 2606 OID 17540)
-- Name: permisos permisos_modulo_accion_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permisos
    ADD CONSTRAINT permisos_modulo_accion_key UNIQUE (modulo, accion);


--
-- TOC entry 5029 (class 2606 OID 17538)
-- Name: permisos permisos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permisos
    ADD CONSTRAINT permisos_pkey PRIMARY KEY (id);


--
-- TOC entry 4989 (class 2606 OID 17261)
-- Name: productos productos_codigo_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.productos
    ADD CONSTRAINT productos_codigo_key UNIQUE (codigo);


--
-- TOC entry 4991 (class 2606 OID 17259)
-- Name: productos productos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.productos
    ADD CONSTRAINT productos_pkey PRIMARY KEY (id);


--
-- TOC entry 5011 (class 2606 OID 17389)
-- Name: proyectos proyectos_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.proyectos
    ADD CONSTRAINT proyectos_nombre_key UNIQUE (nombre);


--
-- TOC entry 5013 (class 2606 OID 17387)
-- Name: proyectos proyectos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.proyectos
    ADD CONSTRAINT proyectos_pkey PRIMARY KEY (id);


--
-- TOC entry 5035 (class 2606 OID 17587)
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- TOC entry 5037 (class 2606 OID 17589)
-- Name: refresh_tokens refresh_tokens_token_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_key UNIQUE (token);


--
-- TOC entry 5031 (class 2606 OID 17547)
-- Name: rol_permisos rol_permisos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rol_permisos
    ADD CONSTRAINT rol_permisos_pkey PRIMARY KEY (rol_id, permiso_id);


--
-- TOC entry 5023 (class 2606 OID 17526)
-- Name: roles roles_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_nombre_key UNIQUE (nombre);


--
-- TOC entry 5025 (class 2606 OID 17524)
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- TOC entry 4997 (class 2606 OID 17290)
-- Name: terceros terceros_documento_identidad_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terceros
    ADD CONSTRAINT terceros_documento_identidad_key UNIQUE (documento_identidad);


--
-- TOC entry 4999 (class 2606 OID 17288)
-- Name: terceros terceros_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terceros
    ADD CONSTRAINT terceros_pkey PRIMARY KEY (id);


--
-- TOC entry 5039 (class 2606 OID 17607)
-- Name: tipos_comprobante tipos_comprobante_codigo_sunat_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_comprobante
    ADD CONSTRAINT tipos_comprobante_codigo_sunat_key UNIQUE (codigo_sunat);


--
-- TOC entry 5041 (class 2606 OID 17609)
-- Name: tipos_comprobante tipos_comprobante_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_comprobante
    ADD CONSTRAINT tipos_comprobante_nombre_key UNIQUE (nombre);


--
-- TOC entry 5043 (class 2606 OID 17605)
-- Name: tipos_comprobante tipos_comprobante_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_comprobante
    ADD CONSTRAINT tipos_comprobante_pkey PRIMARY KEY (id);


--
-- TOC entry 4985 (class 2606 OID 17241)
-- Name: tipos_existencia tipos_existencia_codigo_sunat_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_existencia
    ADD CONSTRAINT tipos_existencia_codigo_sunat_key UNIQUE (codigo_sunat);


--
-- TOC entry 4987 (class 2606 OID 17239)
-- Name: tipos_existencia tipos_existencia_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_existencia
    ADD CONSTRAINT tipos_existencia_pkey PRIMARY KEY (id);


--
-- TOC entry 5045 (class 2606 OID 17667)
-- Name: tipos_operacion tipos_operacion_codigo_sunat_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_operacion
    ADD CONSTRAINT tipos_operacion_codigo_sunat_key UNIQUE (codigo_sunat);


--
-- TOC entry 5047 (class 2606 OID 17665)
-- Name: tipos_operacion tipos_operacion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_operacion
    ADD CONSTRAINT tipos_operacion_pkey PRIMARY KEY (id);


--
-- TOC entry 4993 (class 2606 OID 17274)
-- Name: tipos_tercero tipos_tercero_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_tercero
    ADD CONSTRAINT tipos_tercero_nombre_key UNIQUE (nombre);


--
-- TOC entry 4995 (class 2606 OID 17272)
-- Name: tipos_tercero tipos_tercero_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tipos_tercero
    ADD CONSTRAINT tipos_tercero_pkey PRIMARY KEY (id);


--
-- TOC entry 4981 (class 2606 OID 17227)
-- Name: unidades_medida unidades_medida_nombre_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidades_medida
    ADD CONSTRAINT unidades_medida_nombre_key UNIQUE (nombre);


--
-- TOC entry 4983 (class 2606 OID 17225)
-- Name: unidades_medida unidades_medida_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.unidades_medida
    ADD CONSTRAINT unidades_medida_pkey PRIMARY KEY (id);


--
-- TOC entry 5033 (class 2606 OID 17564)
-- Name: usuario_roles usuario_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_pkey PRIMARY KEY (usuario_id, rol_id);


--
-- TOC entry 5019 (class 2606 OID 17512)
-- Name: usuarios usuarios_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_email_key UNIQUE (email);


--
-- TOC entry 5021 (class 2606 OID 17510)
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- TOC entry 5055 (class 2606 OID 17359)
-- Name: kardex kardex_movimiento_detalle_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kardex
    ADD CONSTRAINT kardex_movimiento_detalle_id_fkey FOREIGN KEY (movimiento_detalle_id) REFERENCES public.movimientos_detalle(id);


--
-- TOC entry 5056 (class 2606 OID 17354)
-- Name: kardex kardex_producto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kardex
    ADD CONSTRAINT kardex_producto_id_fkey FOREIGN KEY (producto_id) REFERENCES public.productos(id);


--
-- TOC entry 5048 (class 2606 OID 17405)
-- Name: movimientos_cabecera movimientos_cabecera_area_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_cabecera
    ADD CONSTRAINT movimientos_cabecera_area_id_fkey FOREIGN KEY (area_id) REFERENCES public.areas(id);


--
-- TOC entry 5049 (class 2606 OID 17415)
-- Name: movimientos_cabecera movimientos_cabecera_centro_costo_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_cabecera
    ADD CONSTRAINT movimientos_cabecera_centro_costo_id_fkey FOREIGN KEY (centro_costo_id) REFERENCES public.centros_costo(id);


--
-- TOC entry 5050 (class 2606 OID 17410)
-- Name: movimientos_cabecera movimientos_cabecera_proyecto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_cabecera
    ADD CONSTRAINT movimientos_cabecera_proyecto_id_fkey FOREIGN KEY (proyecto_id) REFERENCES public.proyectos(id);


--
-- TOC entry 5051 (class 2606 OID 17307)
-- Name: movimientos_cabecera movimientos_cabecera_tercero_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_cabecera
    ADD CONSTRAINT movimientos_cabecera_tercero_id_fkey FOREIGN KEY (tercero_id) REFERENCES public.terceros(id);


--
-- TOC entry 5052 (class 2606 OID 17610)
-- Name: movimientos_cabecera movimientos_cabecera_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_cabecera
    ADD CONSTRAINT movimientos_cabecera_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- TOC entry 5053 (class 2606 OID 17326)
-- Name: movimientos_detalle movimientos_detalle_cabecera_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_detalle
    ADD CONSTRAINT movimientos_detalle_cabecera_id_fkey FOREIGN KEY (cabecera_id) REFERENCES public.movimientos_cabecera(id);


--
-- TOC entry 5054 (class 2606 OID 17331)
-- Name: movimientos_detalle movimientos_detalle_producto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_detalle
    ADD CONSTRAINT movimientos_detalle_producto_id_fkey FOREIGN KEY (producto_id) REFERENCES public.productos(id);


--
-- TOC entry 5061 (class 2606 OID 17590)
-- Name: refresh_tokens refresh_tokens_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- TOC entry 5057 (class 2606 OID 17553)
-- Name: rol_permisos rol_permisos_permiso_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rol_permisos
    ADD CONSTRAINT rol_permisos_permiso_id_fkey FOREIGN KEY (permiso_id) REFERENCES public.permisos(id) ON DELETE CASCADE;


--
-- TOC entry 5058 (class 2606 OID 17548)
-- Name: rol_permisos rol_permisos_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.rol_permisos
    ADD CONSTRAINT rol_permisos_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- TOC entry 5059 (class 2606 OID 17570)
-- Name: usuario_roles usuario_roles_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- TOC entry 5060 (class 2606 OID 17565)
-- Name: usuario_roles usuario_roles_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_roles
    ADD CONSTRAINT usuario_roles_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


-- Completed on 2026-12-10 18:31:00

--
-- PostgreSQL database dump complete
--

\unrestrict QEgd2eP3STujjKT1dCbrBU0iULkjh2lhc4u1cv9Lavm3HPcgvL6OhxjI3ivVYQb

