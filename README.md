# Suggest Sentence

An application designed to help English learners create contextual example sentences for difficult vocabulary using their Anki flashcards and the Google Gemini AI.

## About The Project

When learning a new language, it's often difficult to remember new words without seeing them in context. This application bridges that gap by connecting directly to a user's Anki flashcard collection. It identifies words the user has struggled with on a specific day and leverages the power of the Google Gemini AI to generate relevant, level-appropriate example sentences.

This tool streamlines the process of creating richer, more effective flashcards, helping users move from simply memorizing a word to truly understanding its usage.

## Features

*   **Date-based Card Search**: Select a date to find flashcards you got wrong on that day.
*   **Anki Integration**: Fetches mistaken words directly from a running Anki instance via the AnkiConnect add-on.
*   **Guided AI Prompts**: Allows the selection of one "main word" and several "sub words" to create highly relevant prompts for the AI.
*   **AI-Powered Sentence Generation**: Calls the Google Gemini API to generate five contextual sentences tailored for English learners.
*   **Simple UI**: Displays the generated sentences in a clean, readable list.
*   **One-Tap Copy**: Easily copy any generated sentence to the clipboard to use in your studies or add to your Anki cards.

## How It Works

1.  **Select Date**: The user picks a date from the calendar.
2.  **Select Words**: The app fetches mistaken words from Anki for the selected date. The user chooses a primary word and secondary words to provide context for the AI.
3.  **Generate Sentences**: The app sends the selected words to the Gemini API with a carefully crafted prompt.
4.  **Review & Copy**: The AI-generated sentences are displayed, ready to be copied and used.

## Prerequisites

Before you can run this application, you will need the following:

*   **Flutter SDK**: [Installation Guide](https://flutter.dev/docs/get-started/install)
*   **Anki**: The desktop flashcard application must be installed and running. [Download Anki](https://apps.ankiweb.net/)
*   **AnkiConnect Add-on**: This Anki add-on must be installed to allow the app to communicate with your Anki collection. [AnkiConnect on AnkiWeb](https://ankiweb.net/shared/info/2055492159)
*   **Google Gemini API Key**: You need an API key for the Google Gemini API. [Get API Key](https://ai.google.dev/)

## Getting Started

1.  **Clone the repository:**
    ```sh
    git clone https://github.com/your_username/suggest_sentence.git
    ```
2.  **Set up the Gemini API Key:**
    Set the API key as an environment variable named `GEMINI_API_KEY`. How you do this depends on your operating system.

3.  **Run Anki:**
    Make sure your Anki desktop application is running with the AnkiConnect add-on enabled.

4.  **Install dependencies:**
    ```sh
    flutter pub get
    ```
5.  **Run the app:**
    ```sh
    flutter run
    ```
