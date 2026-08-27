create table if not exists dim_date (
    date_key int primary key,
    date_value timestamp,
    year int,
    month int,
    day int,
    day_name varchar(10),
    month_name varchar(10),
    quarter int,
    is_weekend boolean,
    is_month_start boolean,
    is_month_end boolean,
    is_quarter_start boolean,
    is_quarter_end boolean,
    is_year_start boolean,
    is_year_end boolean
);

create table if not exists dim_merchant (
    merchant_key int primary key,
    merchant_name varchar(100),
    merchant_category varchar(50),
    merchant_location varchar(100),
    merchant_email varchar(100),
    merchant_phone varchar(20),
    effective_date date,
    end_date date,
    is_active boolean
);

create table if not exists dim_transaction_status (
    transaction_status_key int primary key,
    transaction_status_name varchar(50)
);

create table if not exists dim_bank (
    bank_key int primary key,
    bank_name varchar(100),
    bank_location varchar(100),
    bank_email varchar(100),
    bank_phone varchar(20),
    effective_date date,
    end_date date,
    is_active boolean
);

create table if not exists dim_customer (
    customer_key int primary key,
    customer_name varchar(100),
    customer_email varchar(100),
    customer_phone varchar(20),
    customer_address varchar(200),
    effective_date date,
    end_date date,
    is_active boolean
);

create table if not exists dim_account (
    account_key int primary key,
    account_number varchar(20),
    account_type varchar(50),
    account_status varchar(50),
    customer_key int,
    effective_date date,
    end_date date,
    is_active boolean,
    foreign key (customer_key) references dim_customer(customer_key)
);

create table if not exists dim_currency (
    currency_key int primary key,
    currency_code varchar(10),
    currency_name varchar(50),
    currency_symbol varchar(10)
);

create table if not exists dim_payment_method (
    payment_method_key int primary key,
    payment_method_name varchar(50)
);

create table if not exists dim_transaction_type (
    transaction_type_key int primary key,
    transaction_type_name varchar(50)
);

create table if not exists fact_transaction (
    transaction_key int primary key,
    transaction_id varchar(50),
    date_key int,
    merchant_key int,
    transaction_status_key int,
    sender_bank_key int,
    receiver_bank_key int,
    customer_key int,
    sender_account_key int,
    receiver_account_key int,
    transaction_currency_key int,
    payment_method_key int,
    transaction_type_key int,
    transaction_amount decimal(18, 2),
    transaction_fee decimal(18, 2),
    net_transaction_amount decimal(18, 2),
    transaction_description varchar(200),
    original_transaction_key int,
    is_reversal boolean,
    foreign key (date_key) references dim_date(date_key),
    foreign key (merchant_key) references dim_merchant(merchant_key),
    foreign key (transaction_status_key) references dim_transaction_status(transaction_status_key),
    foreign key (sender_bank_key) references dim_bank(bank_key),
    foreign key (receiver_bank_key) references dim_bank(bank_key),
    foreign key (customer_key) references dim_customer(customer_key),
    foreign key (sender_account_key) references dim_account(account_key),
    foreign key (receiver_account_key) references dim_account(account_key),
    foreign key (transaction_currency_key) references dim_currency(currency_key),
    foreign key (payment_method_key) references dim_payment_method(payment_method_key),
    foreign key (transaction_type_key) references dim_transaction_type(transaction_type_key)
);
