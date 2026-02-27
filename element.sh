#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=periodic_table --tuples-only -c"

MAIN_FUNCTION() {

  # se no argomento
  if [[ -z $1 ]]
  then 
    echo "Please provide an element as an argument."
    exit
  fi

  INPUT=$1

  # Determina il tipo di argomento
  if [[ $INPUT =~ ^[0-9]+$ ]]
  then
    # se numero → atomic_number
    QUERY_PARAM="e.atomic_number"
  elif [[ $INPUT =~ ^[A-Za-z]{1,2}$ ]]
  then
    # se simbolo → symbol
    QUERY_PARAM="e.symbol"
  else
    # se parola → name
    QUERY_PARAM="e.name"
  fi

  # Query completa
  QUERY="SELECT e.atomic_number, e.symbol, t.type, p.atomic_mass, e.name, p.melting_point_celsius, p.boiling_point_celsius 
         FROM elements e 
         INNER JOIN properties p ON e.atomic_number = p.atomic_number 
         INNER JOIN types t ON p.type_id = t.type_id 
         WHERE $QUERY_PARAM = '$INPUT';"

  RESULT=$($PSQL "$QUERY")

  # se argomento non trovato
  if [[ -z $RESULT ]]
  then
    echo "I could not find that element in the database."
    exit
  fi

  # se argomento trovato
  echo "$RESULT" | while read ATOMIC_NUMBER BAR SYMBOL BAR TYPE BAR ATOMIC_MASS BAR NAME BAR MELTING BAR BOILING
  do
    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
  done
}

MAIN_FUNCTION "$1"

