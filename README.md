# Quiz Game - Applicazione Mobile Flutter

Applicazione mobile sviluppata in Flutter che implementa un gioco di quiz interattivo utilizzando l'API di OpenTriviaDB.

## Obiettivi del Progetto

Questo progetto è stato realizzato per dimostrare le seguenti competenze:

1. **Connessione e consumo di API REST**: Implementazione di chiamate HTTP per recuperare dati da servizi esterni
2. **Gestione dello stato**: Utilizzo di StatefulWidget per la gestione dinamica dell'interfaccia utente
3. **Navigazione**: Implementazione del sistema di routing di Flutter per la navigazione tra schermate
4. **Parsing JSON**: Deserializzazione di dati JSON in modelli Dart
5. **Logica applicativa**: Implementazione di algoritmi per la verifica delle risposte e il calcolo del punteggio

## Requisiti Tecnici

### Ambiente di Sviluppo
- Flutter SDK 3.0+
- Dart SDK 2.17+
- Android Studio o Visual Studio Code
- Emulatore Android/iOS o dispositivo fisico

### Dipendenze
```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
```

## Installazione e Configurazione

### 1. Creazione del Progetto
```bash
flutter create quiz_game
cd quiz_game
```

### 2. Configurazione Dipendenze
Aggiungere la dipendenza HTTP nel file `pubspec.yaml` e eseguire:
```bash
flutter pub get
```

### 3. Permessi di Rete (Android)
Modificare il file `android/app/src/main/AndroidManifest.xml`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    
    <application ...>
        ...
    </application>
</manifest>
```

### 4. Esecuzione
```bash
flutter run
```

## Architettura dell'Applicazione

### Struttura del Codice
```
lib/main.dart
├── QuizApp (MaterialApp)
├── Models
│   └── Question
├── Services
│   └── QuizService
└── Screens
    ├── HomeScreen
    ├── QuizScreen
    └── ResultScreen
```

### Componenti Principali

#### 1. Model Layer - Question
```dart
class Question {
  final String question;
  final List<String> options;
  final String correctAnswer;
}
```
Rappresenta il modello dati per una singola domanda del quiz. Include metodi per il parsing JSON e la decodifica HTML.

#### 2. Service Layer - QuizService
```dart
class QuizService {
  static Future<List<Question>> fetch(String? difficulty)
}
```
Gestisce le chiamate HTTP all'API di OpenTriviaDB. Implementa pattern asincrono con Future per operazioni non bloccanti.

#### 3. Presentation Layer - Screens

**HomeScreen**: Schermata iniziale che permette la selezione del livello di difficoltà.

**QuizScreen**: Schermata principale del quiz che gestisce:
- Visualizzazione delle domande
- Raccolta delle risposte dell'utente
- Validazione delle risposte
- Calcolo del punteggio
- Navigazione tra le domande

**ResultScreen**: Schermata finale che mostra il punteggio ottenuto e permette di iniziare una nuova partita.

## API Integration

### OpenTriviaDB API

**Endpoint**: `https://opentdb.com/api.php`

**Parametri**:
- `amount`: Numero di domande da recuperare (10)
- `difficulty`: Livello di difficoltà (easy, medium, hard)

**Esempio di richiesta**:
```
GET https://opentdb.com/api.php?amount=10&difficulty=medium
```

**Struttura della risposta JSON**:
```json
{
  "response_code": 0,
  "results": [
    {
      "question": "Testo della domanda",
      "correct_answer": "Risposta corretta",
      "incorrect_answers": ["Opzione 1", "Opzione 2", "Opzione 3"]
    }
  ]
}
```

## Logica Applicativa

### Flusso dell'Applicazione

1. **Inizializzazione**: L'utente seleziona il livello di difficoltà dalla HomeScreen
2. **Caricamento Dati**: QuizService effettua una chiamata HTTP asincrona all'API
3. **Parsing**: I dati JSON vengono deserializzati in oggetti Question
4. **Randomizzazione**: Le opzioni di risposta vengono mescolate casualmente
5. **Presentazione**: Le domande vengono presentate sequenzialmente all'utente
6. **Validazione**: Ad ogni risposta, l'applicazione verifica la correttezza confrontando con `correctAnswer`
7. **Scoring**: Il punteggio viene incrementato per ogni risposta corretta
8. **Risultati**: Al termine, viene calcolata la percentuale di successo e mostrato un feedback

### Gestione dello Stato

L'applicazione utilizza `StatefulWidget` per gestire:
- Lista delle domande caricate
- Indice della domanda corrente
- Punteggio totale
- Risposta selezionata dall'utente
- Stato di risposta (answered/not answered)

### Pattern di Navigazione

Utilizzo di `Navigator` per la gestione dello stack delle route:
- `Navigator.push`: Navigazione verso nuova schermata
- `Navigator.pushReplacement`: Sostituzione della schermata corrente
- `Navigator.pushAndRemoveUntil`: Reset completo dello stack di navigazione

## Gestione degli Errori

L'applicazione implementa gestione base degli errori per:
- Fallimento della connessione di rete
- Timeout delle richieste HTTP
- Errori di parsing JSON
- Visualizzazione di indicatore di caricamento durante operazioni asincrone

## Testing e Debug

### Verifica Funzionalità
1. Testare la connessione API con diverse difficoltà
2. Verificare il corretto calcolo del punteggio
3. Testare la navigazione tra tutte le schermate
4. Verificare il comportamento con connessione assente

### Debug
```bash
flutter run --debug
flutter logs
```

## Possibili Estensioni

- Implementazione di categorie di domande personalizzate
- Aggiunta di timer per le risposte
- Sistema di persistenza dei punteggi migliori
- Modalità multiplayer locale
- Statistiche dettagliate delle performance

## Riferimenti Tecnici

- **Flutter Documentation**: https://docs.flutter.dev/
- **Dart Language**: https://dart.dev/guides
- **HTTP Package**: https://pub.dev/packages/http
- **OpenTriviaDB API**: https://opentdb.com/api_config.php
- **Material Design**: https://m3.material.io/

## Conclusioni

Questo progetto dimostra l'applicazione pratica di concetti fondamentali dello sviluppo mobile con Flutter, inclusa l'integrazione di API esterne, la gestione dello stato dell'applicazione e l'implementazione di una logica di gioco funzionale.