#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

MAIN() {
  USER_DATA=$($PSQL "SELECT user_id, COUNT(*), MIN(number_of_guesses) FROM users INNER JOIN games USING(user_id) WHERE name='$USERNAME' GROUP BY(user_id)")

  if [[ -z $USER_DATA ]]
    then
    NEW_USER=$($PSQL "INSERT INTO users(name) VALUES('$USERNAME')")
    USER_ID=$($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'")
    
    echo "Welcome, $USERNAME! It looks like this is your first time here."
    
    else
    IFS='|' read -r USER_ID GAME_COUNT MIN_GUESSES <<< $USER_DATA
    echo "Welcome back, $USERNAME! You have played $GAME_COUNT games, and your best game took $MIN_GUESSES guesses."
  fi    
    
  echo "Guess the secret number between 1 and 1000:"

  NUMBER=$(( RANDOM % 1000 + 1 ))
  GUESS=0
  INPUT=0

  while [[ $INPUT != $NUMBER ]]
    do
    (( GUESS++ ))
    read INPUT

    if [[ ! $INPUT =~ ^[0-9]+$ ]]
        then
        INPUT=0
        echo "That is not an integer, guess again:"

        else
        if [[ $INPUT -lt $NUMBER ]]
          then
          echo "It's lower than that, guess again:"

          elif [[ $INPUT -gt $NUMBER ]]
          then
          echo "It's higher than that, guess again:"

          else
          echo "You guessed it in $GUESS tries. The secret number was $NUMBER. Nice job!"
          WIN=$($PSQL "INSERT INTO games(user_id, number_of_guesses) VALUES($USER_ID, '$GUESS')")
        fi
      fi
    done
}

MAIN $USERNAME