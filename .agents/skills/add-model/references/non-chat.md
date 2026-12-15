# Embedding and media models

Read this in addition to `fields.md` when `spec.type` is `embedding`, or the model produces images, video or audio. Copy the closest sibling of the same vendor; these rules only list what differs from chat models.

## Embeddings

- `capability: embedding`; `type: embedding`.
- `description` may be omitted.
- `iconUrl` as the vendor's icon when the themes repo has one (`gpt3.svg` for OpenAI, `Cohere.svg`, `Gemini.svg`); omit it for Amazon (none in the themes repo). No `inputAttachmentTypes`.
- `limits`: `maxPromptTokens` only.
- `pricing`: `prompt` only, no `completion`. Google embeddings are billed per character: `unit: char_without_whitespace`; copy the sibling embedding and check that the number's scale matches the unit.
- `features`: `system_prompt_supported` as the sibling has it.
- GCP embeddings the adapter does not serve at a global endpoint use `upstreams: []`; see `_providers/gcp.md`.

## Image, video and audio

- `capability`: `image`, `video`, `audio` (chat models with audio I/O, e.g. `gpt-audio`), `tts` (text-to-speech, `audio/speech` upstream) or `stt` (speech-to-text, `audio/transcriptions` upstream); `modality` from the model card.
- `type` for speech-to-text models (`capability: stt`) is `transcription`, and for safety/moderation models (e.g. `gpt-oss-safeguard`) it is `moderation`. Core serves both as chat (same `openaiChatCompletions` interface); the type only sets the `transcription` / `moderation` capability flag in the model listing. Needs Core with the new types on every pod.
- Pricing is rarely per token. Follow the sibling's convention (`prompt: "0"`, `completion: "<per unit>"`) and never fold per-unit prices (Veo per second, grounding per 1,000 queries) into token fields.
- A `unit` that disagrees with the number's scale is a suspected error: report it.
- Adapter-specific options (Imagen, Veo, Sora, DALL-E / GPT Image, TTS/STT) are in the provider file's Adapter facts. The `compatible_model_id` mechanism is ineffective for Imagen.
