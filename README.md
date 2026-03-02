# Interprete Instantâneo

Aplicativo Flutter (Android/iOS) com backend Node.js/Express para conversação bilíngue em tempo real por chunks curtos de áudio.

## Arquitetura

- **App mobile (Flutter + Riverpod)**
  - `lib/ui`: telas Setup + Conversa
  - `lib/state`: controlador do pipeline
  - `lib/services`: captura de áudio, chamadas backend e fila de TTS
- **Backend (Node.js + Express)**
  - Endpoints: `/stt`, `/translate`, `/tts`, `/interpret`
  - Validação com `express-validator`
  - Upload de áudio via `multer`

> As chaves de API ficam apenas no backend via variáveis de ambiente.

## Requisitos

- Flutter 3.22+
- Dart 3.2+
- Node.js 20+

## 1) Rodar backend local

```bash
cd backend
cp .env.example .env
npm install
npm run start
```

Servidor padrão: `http://localhost:3000`

### Variáveis de ambiente

- `PORT`: porta HTTP do backend
- `OPENAI_API_KEY`: chave da API (não usar no app)
- `OPENAI_MODEL_STT`: modelo de STT
- `OPENAI_MODEL_TRANSLATE`: modelo de tradução
- `OPENAI_MODEL_TTS`: modelo de TTS

## 2) Rodar app Flutter

Na raiz do projeto:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

### Observações de rede

- Emulador Android: usar `10.0.2.2` para acessar host local.
- iOS Simulator: geralmente `http://localhost:3000`.

## Permissões de microfone

### Android (`android/app/src/main/AndroidManifest.xml`)

Adicionar:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
```

### iOS (`ios/Runner/Info.plist`)

Adicionar:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Precisamos do microfone para interpretar sua conversa em tempo real.</string>
```

## Pipeline instantâneo implementado

1. Captura de áudio PCM mono (16kHz) via stream.
2. Cálculo de amplitude para nível de microfone e avisos.
3. VAD simples por threshold com ajuste de agressividade no **Modo barulhento**.
4. Chunking curto (~0.7–1.5s) e fechamento de frase por pausa.
5. Para cada chunk: chamada `/interpret` e atualização imediata de transcript/tradução parcial.
6. Frase final: enfileira TTS para evitar sobreposição.

## Tratamento de erros incluído

- Permissão de microfone negada
- Erro de rede/timeout no pipeline
- Upload de áudio com limite de tamanho
- Estados visuais: Ouvindo / Processando / Falando / Erro

## Próximos passos recomendados

- Trocar mocks por integração real de STT/Translate/TTS em streaming.
- Persistir histórico e implementar de fato “Repetir últimos 10s”.
- Incluir reconexão automática e retry exponencial.
