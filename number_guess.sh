#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

NUMBER_TO_GUESS=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_TRIES=0

echo "Enter your username:"
read -r USERNAME

USER_DATA=$($PSQL "
  SELECT username, games_played, best_game
  FROM games
  WHERE username='$USERNAME';
")

if [[ -z $USER_DATA ]]; then
  echo "Welcome, $USERNAME! It looks like this is your first time here."

  $PSQL "
    INSERT INTO games (username, games_played, best_game)
    VALUES ('$USERNAME', 0, NULL);
  " > /dev/null
else
  IFS="|" read -r DB_USERNAME GAMES_PLAYED BEST_GAME <<< "$USER_DATA"

  echo "Welcome back, $DB_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"

while true; do
  read -r GUESS

  if [[ ! $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  GUESS=$((10#$GUESS))

  NUMBER_OF_TRIES=$((NUMBER_OF_TRIES + 1))

  if (( GUESS < NUMBER_TO_GUESS )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > NUMBER_TO_GUESS )); then
    echo "It's lower than that, guess again:"
  else
    break
  fi
done

echo "You guessed it in $NUMBER_OF_TRIES tries. The secret number was $NUMBER_TO_GUESS. Nice job!"

$PSQL "
  UPDATE games
  SET
    games_played = COALESCE(games_played, 0) + 1,
    best_game = CASE
      WHEN best_game IS NULL OR best_game > $NUMBER_OF_TRIES
      THEN $NUMBER_OF_TRIES
      ELSE best_game
    END
  WHERE username='$USERNAME';
" > /dev/null

