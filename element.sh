#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"
ARG1=$1

if [[ -z $ARG1 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

if [[ $ARG1 =~ ^[0-9]+$ ]]; then
  # Numeric input → query atomic_number
  RESULT=$($PSQL "
    SELECT e.atomic_number, e.name, e.symbol, p.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
    FROM elements e
    JOIN properties p USING (atomic_number)
    WHERE e.atomic_number=$ARG1;
  ")
else
  # Non-numeric input → query symbol or name
  RESULT=$($PSQL "
    SELECT e.atomic_number, e.name, e.symbol, p.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
    FROM elements e
    JOIN properties p USING (atomic_number)
    WHERE e.symbol='$ARG1' OR e.name='$ARG1';
  ")
fi

if [[ -z $RESULT ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< $(echo $RESULT | tr '|' ' ')

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."