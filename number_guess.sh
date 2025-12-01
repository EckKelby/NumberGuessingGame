#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESS_COUNT=0

echo "Enter your username:"
read USERNAME
USERNAME=${USERNAME:0:22}

USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]; then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, NULL)" > /dev/null
  GAMES_PLAYED=0
  BEST_GAME=NULL
else
  GAMES_PLAYED=$(echo $USER_DATA | cut -d'|' -f1)
  BEST_GAME=$(echo $USER_DATA | cut -d'|' -f2)

  if [[ $GAMES_PLAYED -eq 0 || -z $BEST_GAME || $BEST_GAME == "NULL" ]]; then
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took no guesses yet."
  else
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  fi
fi

echo "Guess the secret number between 1 and 1000:"

while read GUESS; do
  ((GUESS_COUNT++))

  if ! [[ $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  if [[ $GUESS -eq $SECRET_NUMBER ]]; then
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"

    NEW_GAMES=$((GAMES_PLAYED + 1))

    if [[ $BEST_GAME == "NULL" || $GUESS_COUNT -lt $BEST_GAME ]]; then
      $PSQL "UPDATE users SET games_played = $NEW_GAMES, best_game = $GUESS_COUNT WHERE username = '$USERNAME'" > /dev/null
    else
      $PSQL "UPDATE users SET games_played = $NEW_GAMES WHERE username = '$USERNAME'" > /dev/null
    fi
    break
  fi

  if [[ $GUESS -gt $SECRET_NUMBER ]]; then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done