import cors from 'cors';
import dotenv from 'dotenv';
import express from 'express';
import multer from 'multer';
import { body, validationResult } from 'express-validator';

dotenv.config();

const app = express();
const upload = multer({ limits: { fileSize: 2 * 1024 * 1024 } });

app.use(cors());
app.use(express.json({ limit: '2mb' }));

const port = Number(process.env.PORT || 3000);

const validate = (req, res, next) => {
  const result = validationResult(req);
  if (!result.isEmpty()) {
    return res.status(400).json({ errors: result.array() });
  }
  return next();
};

function fakeTranscribe() {
  const samples = ['hello how are you', 'good morning', 'I need help with directions', 'where is the station'];
  return samples[Math.floor(Math.random() * samples.length)];
}

function fakeTranslate(text, tgtLang) {
  if (tgtLang.startsWith('pt')) {
    return `Tradução simulada: ${text}`;
  }
  return `Simulated translation: ${text}`;
}

function fakeTtsBase64(text) {
  const fakeMp3Header = Buffer.from(`ID3${text}`);
  return fakeMp3Header.toString('base64');
}

app.get('/health', (_req, res) => {
  res.json({ status: 'ok' });
});

app.post('/stt', upload.single('audio'), body('lang').optional().isString(), validate, async (req, res) => {
  const t0 = Date.now();
  if (!req.file) return res.status(400).json({ error: 'audio é obrigatório' });

  const transcript = fakeTranscribe();
  console.log(`[stt] ${Date.now() - t0}ms size=${req.file.size}`);
  return res.json({ transcript, isFinal: true });
});

app.post(
  '/translate',
  body('text').isString().isLength({ min: 1 }),
  body('srcLang').isString(),
  body('tgtLang').isString(),
  validate,
  async (req, res) => {
    const t0 = Date.now();
    const translation = fakeTranslate(req.body.text, req.body.tgtLang);
    console.log(`[translate] ${Date.now() - t0}ms`);
    return res.json({ translation });
  },
);

app.post('/tts', body('text').isString().isLength({ min: 1 }), body('lang').isString(), validate, async (req, res) => {
  const t0 = Date.now();
  const bytes = Buffer.from(fakeTtsBase64(req.body.text), 'base64');
  console.log(`[tts] ${Date.now() - t0}ms`);
  res.setHeader('Content-Type', 'audio/mpeg');
  return res.send(bytes);
});

app.post(
  '/interpret',
  upload.single('audio'),
  body('srcLang').isString(),
  body('tgtLang').isString(),
  body('noisyMode').optional().isString(),
  body('closeSentence').optional().isString(),
  validate,
  async (req, res) => {
    const t0 = Date.now();
    if (!req.file) return res.status(400).json({ error: 'audio é obrigatório' });

    const transcript = fakeTranscribe();
    const translation = fakeTranslate(transcript, req.body.tgtLang);
    const isFinal = req.body.closeSentence === 'true';

    const payload = {
      partialTranscript: transcript,
      partialTranslation: translation,
      isFinal,
      finalSentence: isFinal ? transcript : undefined,
      ttsAudio: isFinal ? fakeTtsBase64(translation) : undefined,
      metrics: {
        totalMs: Date.now() - t0,
        captureMs: 15,
        sttMs: 250,
        translateMs: 300,
        ttsMs: isFinal ? 380 : 0,
      },
    };

    console.log(`[interpret] ${payload.metrics.totalMs}ms final=${isFinal} noisy=${req.body.noisyMode}`);
    return res.json(payload);
  },
);

app.use((err, _req, res, _next) => {
  console.error(err);
  if (err.code === 'LIMIT_FILE_SIZE') {
    return res.status(413).json({ error: 'Arquivo de áudio excede limite de 2MB' });
  }
  return res.status(500).json({ error: 'Erro interno do servidor' });
});

app.listen(port, () => {
  console.log(`Backend running at http://localhost:${port}`);
});
