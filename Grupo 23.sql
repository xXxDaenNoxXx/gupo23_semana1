
/*
**********************************************************************************************************
*INICIO DEL BLOQUE ANONIMO
**********************************************************************************************************
*/

--CASO 1
--Limpiar las variables BIND
UNDEFINE b_run:
UNDEFINE b_dv:
--Declaracion de variables BIND
VAR b_run NUMBER;
VAR b_dv VARCHAR2(1);
VAR b_pesos_normales NUMBER;
VAR b_pesos_extra1 NUMBER;
VAR b_pesos_extra2 NUMBER;
VAR b_pesos_extra3 NUMBER;
------------------------
KAREN 
EXEC :b_run :=21242003
EXEC :b_dv :='4'
*/
------------------------
/*SILVANA  
EXEC :b_run :=22176845
EXEC :b_dv :='2'
*/
-----------------------
/*DENISSE 
EXEC :b_run :=18858542 
EXEC :b_dv :='6'
*/
-----------------------
/*AMANDA  
EXEC :b_run :=22558061
EXEC :b_dv :='8'
*/
-----------------------
/*LUIS  
EXEC :b_run :=21300628
EXEC :b_dv :='2'
*/
-----------------------
--PESOS
EXEC :b_pesos_normales := 1200;
EXEC :b_pesos_extra1 := 100;
EXEC :b_pesos_extra2 := 300;
EXEC :b_pesos_extra3 := 550;

DECLARE 
 --VARIABLES PARA ALMACENAR A LOS CLIENTES
    v_nro_cliente NUMBER;
    v_run_cliente VARCHAR2(15);
    v_nombre_cliente VARCHAR2(100);
    v_tipo_cliente VARCHAR2(50);
    v_monto_solicitado_total NUMBER := 0;
    v_pesos_normales_total NUMBER := 0;
    v_pesos_extras_total NUMBER := 0;
    v_pesos_todos_total NUMBER := 0;
    
    --VARIABLES PARA LOS TRAMOS
    v_tramo_inferior_1 NUMBER := 0;
    v_tramo_superior_1 NUMBER := 1000000;
    v_tramo_inferior_2 NUMBER := 1000001;
    v_tramo_superior_2 NUMBER := 3000000;
    v_tramo_inferior_3 NUMBER := 3000001;

BEGIN 
    SELECT
        c.nro_cliente AS "NRO_CLIENTE",
        TO_CHAR(c.numrun,'99G999G999') || '-' || c.dvrun AS "RUN_CLIENTE",
        UPPER(c.pnombre) || ' ' || UPPER(c.snombre) || ' ' || UPPER(c.appaterno) || ' ' || UPPER(c.apmaterno) AS "NOMBRE_CLIENTE",
        tc.nombre_tipo_cliente AS "TIPO_CLIENTE", 
        NVL(SUM(cc.monto_solicitado),0) AS "MONTO_SOLIC_CREDITOS"
    INTO
        v_nro_cliente,
        v_run_cliente,
        v_nombre_cliente,
        v_tipo_cliente,
        v_monto_solicitado_total
    FROM CLIENTE c
        INNER JOIN TIPO_CLIENTE tc ON c.cod_tipo_cliente = tc.cod_tipo_cliente
        LEFT JOIN CREDITO_CLIENTE cc ON C.nro_cliente = cc.nro_cliente
     WHERE c.numrun = :b_run 
        AND c.dvrun = :b_dv
-- HACE EL FILTRO SEGUN EL AÑO
        AND EXTRACT(YEAR FROM cc.fecha_solic_cred) = EXTRACT(YEAR FROM SYSDATE) - 1
    GROUP BY c.nro_cliente, c.pnombre, c.snombre, c.appaterno, c.apmaterno,
             tc.nombre_tipo_cliente, c.numrun, c.dvrun;  
        
--CALCULA QUE POR $100.000 DE PRESTAMO SE OBTIENE $1.200
    v_pesos_normales_total := TRUNC(v_monto_solicitado_total / 100000) * :b_pesos_normales;
    
    -- ESTE IF VERIFICA SI ES TRABAJADOR INDEPENDIENTE
    IF v_tipo_cliente = 'Trabajadores independientes' THEN
        --ESTE IF VA VERIFICANDO EN QUE TRAMO CAE EL TRABAJADOR INDEPENDIENTE
        IF v_monto_solicitado_total <= v_tramo_superior_1 THEN
            v_pesos_extras_total := TRUNC(v_monto_solicitado_total / 100000) * :b_pesos_extra1;
        ELSIF v_monto_solicitado_total BETWEEN v_tramo_inferior_2 AND v_tramo_superior_2 THEN
            v_pesos_extras_total := TRUNC(v_monto_solicitado_total / 100000) * :b_pesos_extra2;
        ELSIF v_monto_solicitado_total >= v_tramo_inferior_3 THEN
            v_pesos_extras_total := TRUNC(v_monto_solicitado_total / 100000) * :b_pesos_extra3;
        END IF;
    ELSE
        --ESTE EL ELSE, SI NO ES TRABAJADOR INDEPENDIENTE LE SUMA $0
        v_pesos_extras_total := 0;
    END IF;
    
    --HACE EL CALCULO TOTAL DE LOS PESOS Y LE ASIGNA EL VALOR A V_PESOS_TODOS_TOTAL
    v_pesos_todos_total := v_pesos_normales_total + v_pesos_extras_total;
    
    --SE REALIZA LA INSERCION EN LA TABLA TODOSUMA
    INSERT INTO CLIENTE_TODOSUMA (
        NRO_CLIENTE,
        RUN_CLIENTE,
        NOMBRE_CLIENTE,
        TIPO_CLIENTE,
        MONTO_SOLIC_CREDITOS,
        MONTO_PESOS_TODOSUMA
    ) VALUES (
        v_nro_cliente,
        v_run_cliente,
        v_nombre_cliente,
        v_tipo_cliente,
        v_monto_solicitado_total,
        v_pesos_todos_total
    );
    --SE CONFIRMA LA TRANSACCION
    COMMIT;
END;
/
--FIN DEL CASO 1
SELECT * FROM CLIENTE_TODOSUMA;

/*
**********************************************************************************************************
*CASO 2
**********************************************************************************************************
*/
--se limpia las variables BIND
DEFINE b_nro_cliente
DEFINE b_nro_solic_credito
DEFINE b_cantidad_cuotas 

--DECLARACION DE LAS VARIABLES BIND

VAR b_nro_cliente NUMBER;
VAR b_nro_solic_credito NUMBER;
VAR b_cantidad_cuotas NUMBER;

-- CLIENTE SEBASTIAN PATRICIO QUINTANA BERRIOS
EXEC :b_nro_cliente := 67;
EXEC :b_nro_solic_credito := 2001;
EXEC :b_cantidad_cuotas := 2;

/*
-- CLIENTE KAREN SOFIA PRADENAS MANDIOLA
EXEC :b_nro_cliente := 85;
EXEC :b_nro_solic_credito := 3004;
EXEC :b_cantidad_cuotas := 1;
*/

/*
-- CLIENTE JULIAN PAUL ARRIAGADA LUJAN 
EXEC :b_nro_cliente := 62;
EXEC :b_nro_solic_credito := 2004;
EXEC :b_cantidad_cuotas := 1;
*/

DECLARE 
    -- VARIABLES PARA DATOS DEL CREDITO
    v_nombre_credito VARCHAR2(50);
    v_valor_ultima_cuota NUMBER;
    v_fecha_ultima_vencimiento DATE;
    v_ultima_cuota_numero NUMBER;
    v_total_creditos_anio_anterior NUMBER;
    v_cliente_tiene_multicreditos NUMBER := 0;
    
    -- VARIABLES DE CALCULO
    v_tasa_interes NUMBER := 0;
    v_nueva_cuota_valor NUMBER;
    v_nueva_fecha_vencimiento DATE;
    v_nuevo_numero_cuota NUMBER;
    
    -- Variables auxiliares
    v_max_cuota NUMBER;
    v_credito_existe NUMBER;
    v_cod_condonacion NUMBER(2);
    
BEGIN 
    -- Primero verificar si existe el credito
    SELECT COUNT(*)
    INTO v_credito_existe
    FROM CREDITO_CLIENTE
    WHERE nro_solic_credito = :b_nro_solic_credito
        AND nro_cliente = :b_nro_cliente;
    
    -- Si no existe el credito, terminar
    IF v_credito_existe = 0 THEN
        RETURN;
    END IF;
    
    -- Obtener el maximo numero de cuota
    SELECT MAX(nro_cuota)
    INTO v_max_cuota
    FROM CUOTA_CREDITO_CLIENTE
    WHERE nro_solic_credito = :b_nro_solic_credito;
    
    -- Si no hay cuotas, terminar
    IF v_max_cuota IS NULL OR v_max_cuota = 0 THEN
        RETURN;
    END IF;
    
    -- Obtener datos de la ultima cuota
    SELECT 
        c.nombre_credito,
        cc.valor_cuota,
        cc.fecha_venc_cuota,
        cc.nro_cuota
    INTO
        v_nombre_credito,
        v_valor_ultima_cuota,
        v_fecha_ultima_vencimiento,
        v_ultima_cuota_numero
    FROM CREDITO_CLIENTE cr
    INNER JOIN CREDITO c ON cr.cod_credito = c.cod_credito
    INNER JOIN CUOTA_CREDITO_CLIENTE cc ON cr.nro_solic_credito = cc.nro_solic_credito
    WHERE cr.nro_solic_credito = :b_nro_solic_credito
        AND cr.nro_cliente = :b_nro_cliente
        AND cc.nro_cuota = v_max_cuota;
    
    -- Verifica si el cliente tiene multicréditos en el año anterior
    SELECT COUNT(DISTINCT cr.nro_solic_credito)
    INTO v_total_creditos_anio_anterior
    FROM CREDITO_CLIENTE cr
    WHERE cr.nro_cliente = :b_nro_cliente
        AND EXTRACT(YEAR FROM cr.fecha_solic_cred) = EXTRACT(YEAR FROM SYSDATE) - 1;
    
    -- Determinar si tiene multicreditos (más de 1 credito el año anterior)
    IF v_total_creditos_anio_anterior > 1 THEN
        v_cliente_tiene_multicreditos := 1;
    END IF;
    
    -- Determinar tasa de interes según tipo de credito Y cantidad de cuotas
    IF v_nombre_credito LIKE '%hipotecario%' OR v_nombre_credito = 'Crédito hipotecario' THEN
        IF :b_cantidad_cuotas = 1 THEN
            v_tasa_interes := 0;  -- Sin interés para 1 cuota
        ELSIF :b_cantidad_cuotas = 2 THEN
            v_tasa_interes := 0.005;  -- 0.5% para 2 cuotas
        END IF;
    ELSIF v_nombre_credito LIKE '%consumo%' OR v_nombre_credito = 'Crédito de consumo' THEN
        IF :b_cantidad_cuotas = 1 THEN
            v_tasa_interes := 0.01;  -- 1% para 1 cuota
        END IF;
    ELSIF v_nombre_credito LIKE '%automotriz%' OR v_nombre_credito = 'Crédito automotriz' THEN
        IF :b_cantidad_cuotas = 1 THEN
            v_tasa_interes := 0.02;  -- 2% para 1 cuota
        END IF;
    END IF;
    
    -- Aplicar condonacion si tiene multicréditos (más de 1 credito el año anterior)
    IF v_cliente_tiene_multicreditos = 1 THEN
        -- Buscar codigo de condonacion
        BEGIN
            SELECT cod_forma_pago INTO v_cod_condonacion
            FROM FORMA_PAGO
            WHERE (UPPER(nombre_forma_pago) LIKE '%CONDON%'
               OR cod_forma_pago = 99)  -- Código especial para condonación
            AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_cod_condonacion := 99;  -- Valor por defecto
        END;
        
        -- Actualizar la ultima cuota original como pagada
        UPDATE CUOTA_CREDITO_CLIENTE
        SET fecha_pago_cuota = fecha_venc_cuota,
            monto_pagado = valor_cuota,
            saldo_por_pagar = 0,
            cod_forma_pago = v_cod_condonacion
        WHERE nro_solic_credito = :b_nro_solic_credito
            AND nro_cuota = v_ultima_cuota_numero;
    END IF;
    
    -- Inicializar variables para nuevas cuotas
    v_nuevo_numero_cuota := v_ultima_cuota_numero;
    v_nueva_fecha_vencimiento := v_fecha_ultima_vencimiento;
    
    -- Insertar nuevas cuotas postergadas
    FOR i IN 1..:b_cantidad_cuotas LOOP
        v_nuevo_numero_cuota := v_nuevo_numero_cuota + 1;
        v_nueva_fecha_vencimiento := ADD_MONTHS(v_nueva_fecha_vencimiento, 1);
        
        -- Calcular valor de la nueva cuota con interes
        v_nueva_cuota_valor := v_valor_ultima_cuota + (v_valor_ultima_cuota * v_tasa_interes);
        
        -- Insertar nueva cuota
        INSERT INTO CUOTA_CREDITO_CLIENTE (
            nro_solic_credito,
            nro_cuota,
            fecha_venc_cuota,
            valor_cuota,
            fecha_pago_cuota,
            monto_pagado,
            saldo_por_pagar,
            cod_forma_pago
        ) VALUES (
            :b_nro_solic_credito,
            v_nuevo_numero_cuota,
            v_nueva_fecha_vencimiento,
            v_nueva_cuota_valor,
            NULL,
            NULL,
            v_nueva_cuota_valor,
            NULL
        );
    END LOOP;
    
    COMMIT;

END;
/

select * from cuota_credito_cliente;