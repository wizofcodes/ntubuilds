# Module 06: AI Integration Patterns

> **Evergreen rating:** ★★★★☆ — AI providers change fast, but ARCHITECTURAL patterns for integrating AI are stabilizing and will persist.

---

## Why This Module Matters

AI features are becoming table stakes. But most tutorials hardcode API calls into UI components. The architectural approach — abstracting AI behind service interfaces — means you can swap OpenAI for Claude, local models, or whatever comes next without rewriting your app.

---

## Core Concepts to Teach

### 1. AI as a Domain Service

**The principle:** AI is an IMPLEMENTATION DETAIL, not a core concept.

```
Domain Layer:
  IAIAnalysisService (interface — what we NEED)
    - analyzeSentiment(text: string): Promise<Sentiment>
    - transcribeAudio(uri: string): Promise<string>
    - describeImage(uri: string): Promise<string>

Infrastructure Layer:
  OpenAIAnalysisService implements IAIAnalysisService
  // Tomorrow: ClaudeAnalysisService, LocalLLMService, etc.
```

**ShelfLife approach:**

- Domain defines `IAIAnalysisService` — the contract
- Infrastructure implements it with OpenAI API calls
- Use cases call the interface, not OpenAI directly
- Swapping providers = changing ONE file

### 2. The Service Interface Pattern

```typescript
// Domain — defines WHAT, not HOW
interface IAIAnalysisService {
  analyzeSentiment(text: string): Promise<{
    sentiment: Sentiment;
    category: Category;
    insight: string;
  }>;
  transcribeAudio(audioUri: string): Promise<string>;
  analyzeImage(imageUri: string): Promise<string>;
}

// Infrastructure — implements HOW
class OpenAIAnalysisService implements IAIAnalysisService {
  async analyzeSentiment(text: string) {
    const response = await openai.chat.completions.create({
      model: "gpt-4o-mini",
      messages: [
        { role: "system", content: SENTIMENT_PROMPT },
        { role: "user", content: text },
      ],
    });
    return this.parseSentimentResponse(response);
  }
}
```

**Why this matters:**

- OpenAI goes down? Switch to fallback.
- Better model released? Change one class.
- Want local models? Implement the same interface.
- Testing? Mock the interface — no API calls in tests.

### 3. Prompt Engineering as Configuration

**Pattern:** Prompts are NOT business logic. Store them as configuration.

```typescript
// Prompts live in infrastructure, not domain
const SENTIMENT_PROMPT = `
Analyze the following journal entry and return:
- sentiment: one of [positive, negative, neutral, mixed]
- category: one of [personal, work, health, relationship, finance, other]
- insight: a brief, empathetic insight (1-2 sentences)

Respond in JSON format only.
`;
```

**Teaching angle:**

- Prompts change frequently — keep them separate
- Version your prompts like configuration
- Validate AI responses against domain types (Sentiment, Category)
- Graceful degradation when AI returns unexpected format

### 4. Async Processing Pattern

**Problem:** AI calls are slow (1-5 seconds). Don't block the UI.

```
User creates stream → Save locally IMMEDIATELY → Show in UI
                          ↓ (background)
                    Queue AI analysis → Call AI service → Update stream
                          ↓
                    Notify UI of update (store refresh)
```

**ShelfLife flow:**

1. User types stream text
2. Save to local DB instantly (fast UX)
3. Kick off AI analysis in background
4. When analysis returns, update the stream with sentiment/category/insight
5. UI reactively updates via store subscription

### 5. Media Processing Pipeline

**Audio transcription:**

```
Record Audio → Save to local file system
    → UploadQueueService adds to queue
    → When online: upload to storage + transcribe via API
    → Update stream with transcription text
```

**Image analysis:**

```
Capture/Select Image → Save to local file system
    → UploadQueueService adds to queue
    → When online: upload to storage + analyze via Vision API
    → Update stream with image description
```

**Key pattern:** Queue-based processing with retry on failure.

### 6. Error Handling for AI Features

AI is inherently unreliable. Plan for it:

| Scenario                   | Strategy                                        |
| -------------------------- | ----------------------------------------------- |
| API timeout                | Retry with exponential backoff (max 3 attempts) |
| Rate limit                 | Queue and process later                         |
| Unexpected response format | Validate against domain types, use defaults     |
| API key invalid            | Graceful degradation — app works without AI     |
| Network offline            | Queue for later processing                      |

```typescript
async analyzeSentiment(text: string): Promise<SentimentResult> {
  try {
    const result = await this.callOpenAI(text);
    return this.validateAndParse(result);
  } catch (error) {
    // Graceful degradation — return neutral defaults
    return {
      sentiment: Sentiment.create('neutral'),
      category: Category.create('other'),
      insight: 'Analysis unavailable at this time.'
    };
  }
}
```

### 7. Cost Management

- Use cheapest model that meets quality bar (gpt-4o-mini vs gpt-4o)
- Cache results — don't re-analyze the same text
- Set daily/monthly spend limits in OpenAI dashboard
- Monitor usage programmatically
- Consider local models for simple tasks (sentiment can be local)

---

## Lesson Structure (Video Script Outline)

### Episode 1: "Adding AI to Your App: Architecture First" (18 min)

```
0:00 - Hook: "Don't import OpenAI in your UI component. Please."
1:00 - The wrong way: API calls in components (show the mess)
3:00 - The right way: AI as a domain service (interface)
6:00 - Build the interface (live code)
9:00 - Implement with OpenAI (live code)
13:00 - Wire it up with dependency injection
15:00 - "Switch from OpenAI to Claude in 5 minutes" (demo)
17:00 - CTA
```

### Episode 2: "Sentiment Analysis in Practice" (20 min)

```
Build sentiment analysis from scratch.
Design the prompt. Parse the response. Validate against domain types.
Show error handling and graceful degradation.
Run it on real scanned receipts from ShelfLife.
```

### Episode 3: "Voice-to-Text + Image Analysis" (20 min)

```
Build audio transcription pipeline.
Build image analysis pipeline.
Show the upload queue handling offline + retry.
Key insight: "Same pattern, different AI capability."
```

---

## Key Diagrams to Create

1. **AI service abstraction** — Interface in domain, implementation in infrastructure
2. **Async processing flow** — Save → Queue → Process → Update
3. **Media pipeline** — Record/Capture → Queue → Upload → Analyze → Store
4. **Error handling tree** — Decision tree for AI failure scenarios

---

## Recommended Reading

- _Designing Machine Learning Systems_ by Chip Huyen (architecture focus)
- OpenAI API documentation (current best practices)
- _Building AI-Powered Products_ — pragmatic patterns emerging
