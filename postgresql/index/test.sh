#!/bin/bash

source ./postgresql/utils.sh

function unique_index_schema {
  echo "
    drop table if exists users;

    create table users (
        id serial primary key,
        name varchar(100) not null,
        email varchar(100) null
    );

    create unique index idx_users_email on users using btree(email);
  "
}

function test_unique_index_allows_multiple_null {
    DIR=$(current_dir ${BASH_SOURCE[0]})

    execute "$(unique_index_schema)"
    execute "INSERT INTO users(name, email) VALUES('Alice', 'alice@example.com');"
    execute "INSERT INTO users(name, email) VALUES('Bob', null);"
    execute "INSERT INTO users(name, email) VALUES('Ken', null);"
    
    execute "SELECT count(*) count FROM users" > $DIR/run.output
    count=`cat ${DIR}/run.output | line 3 | trim`
    assertequals "$count" "3"
}

function test_unique_index_prevents_duplicate_non_null {
    DIR=$(current_dir ${BASH_SOURCE[0]})

    execute "$(unique_index_schema)"
    execute "INSERT INTO users(name, email) VALUES('Alice', 'alice@example.com');"
    execute "INSERT INTO users(name, email) VALUES('Alice2', 'alice@example.com');" 2> $DIR/run.output
    
    error=`cat ${DIR}/run.output | line 1 | trim`
    assertequals "$error" "ERROR:  duplicate key value violates unique constraint \"idx_users_email\""
}
