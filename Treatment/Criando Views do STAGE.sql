/* -------------------- Criando as VIEW do STAGE -------------------- */

CREATE OR REPLACE VIEW vw_dim_customers
AS (
	SELECT 	DISTINCT(A.customer_id)				AS 'idCustomer',
			C.order_id							AS 'idOrder',
			A.customer_zip_code_prefix			AS 'prefix',
			B.cep,
			B.bairro,
			B.estado,
			A.customer_state					AS 'UF',
			B.regiao
	FROM staging_analitycs_olist.st_customers 			A
	LEFT JOIN staging_analitycs_olist.st_api_enderecos	B
		ON A.customer_zip_code_prefix = B.prefix
	LEFT JOIN staging_analitycs_olist.st_orders			C
		ON A.customer_id = C.customer_id
);

    
CREATE OR REPLACE VIEW vw_dim_sellers
AS (
	SELECT	seller_id		AS 'idSeller',
			seller_city		AS 'city',
			seller_state	AS 'UF'
	FROM st_sellers
);


CREATE OR REPLACE VIEW vw_dim_products
AS (
	SELECT	A.product_id				AS 'idProduto',
			B.product_category_name		AS 'categoria'
	FROM st_products				A
	LEFT JOIN st_product_category	B
		ON A.category_name = B.product_category_name
);
    

CREATE OR REPLACE VIEW vw_dim_sellers
AS (
	SELECT	seller_id					AS 'idSeller',
			seller_zip_code_prefix		AS 'prefixo',
			seller_city					AS 'city',
			seller_state				AS 'UF'
	FROM st_sellers
);


CREATE OR REPLACE VIEW vw_fato_orders
AS (
	SELECT	A.order_id							AS 'idOrder',
			A.customer_id						AS 'idCustomer',
			B.seller_id							AS 'idSeller',
			B.product_id						AS 'idProduto',
			B.order_item_id						AS 'qtdItens',
			B.price,		
			B.freight_value						AS 'valor_frete',
			DATE(A.purchase_timestamp)			AS 'data_compra',
			TIME(A.purchase_timestamp)			AS 'hora_compra',
			DATE(A.approved_at)					AS 'data_pagamento',
			TIME(A.approved_at)					AS 'hora_pagamento',
			DATE(A.delivered_carrier_date)		AS 'data_envio_logistica',
			TIME(A.delivered_carrier_date)		AS 'hora_envio_logistica',
			DATE(B.shipping_limit_date)			AS 'data_limite_ordem_logistica',
			TIME(B.shipping_limit_date)			AS 'hora_limite_ordem_logistica',
			DATE(A.estimated_delivery_date)		AS 'data_prevista_entrega_customer',
			DATE(A.delivered_customer_date)		AS 'data_recebido_customer',
			TIME(A.delivered_customer_date)		AS 'hora_recebido_customer',
			C.payment_sequential				AS 'qtd_methods_payments',
			C.payment_type,
			C.payment_installments				AS 'qtd_parcelada'
	FROM staging_analitycs_olist.st_orders									A
	LEFT JOIN staging_analitycs_olist.st_order_items						B
		ON A.order_id = B.order_id				
	LEFT JOIN staging_analitycs_olist.st_order_payments						C
		ON A.order_id = C.order_id
);
    


CREATE OR REPLACE VIEW staging_analitycs_olist.vw_fato_reviews
AS (
	SELECT	A.review_id	AS 'idReview',
			A.order_id	AS 'idOrder',
            B.idCustomer,
			A.score,
			A.comment_title,
			A.comment_message,
			DATE(A.creation_date)		AS 'creation_date',
			DATE(A.answer_timestamp)	AS 'answer_date',
			TIME(A.answer_timestamp)	AS 'answer_time'
	FROM staging_analitycs_olist.st_order_reviews		A
    LEFT JOIN staging_analitycs_olist.vw_fato_orders	B
		ON A.order_id = B.idOrder
);
