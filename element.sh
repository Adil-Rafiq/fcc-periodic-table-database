#!/bin/bash

if [[ ! $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -F , -c"

if [[ $1 =~ ^[0-9]+$ ]]; then
  # Input is numeric → compare atomic_number
  ELEMENT=$($PSQL "
              SELECT *
              FROM elements els
              INNER JOIN properties prps 
                ON prps.atomic_number = els.atomic_number
              INNER JOIN types
                ON types.type_id = prps.type_id
              WHERE els.atomic_number = '$1'"
           )
else
  # Input is not numeric → compare symbol or name
  ELEMENT=$($PSQL "
            SELECT * 
            FROM elements els
            INNER JOIN properties prps 
              ON prps.atomic_number = els.atomic_number
            INNER JOIN types
              ON types.type_id = prps.type_id
            WHERE els.symbol = '$1' OR els.name = '$1' "
          )
fi

if [[ -z $ELEMENT ]]
then
  echo "I could not find that element in the database."
  exit
fi

IFS="," read ATOMIC_NUMBER SYMBOL NAME _ ATOMIC_MASS MELTING_POINT BOILING_POINT _ TYPE _<<< $ELEMENT 
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
