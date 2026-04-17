# Video Scripts - First 5 Videos

> **Format:** 8-12 minute videos  
> **Style:** Screen recording + occasional webcam  
> **Tone:** Professional but approachable, practical focus

---

## VIDEO #1: "Why Your Docker Setup is Probably Wrong"

**Upload:** Tuesday, April 1, 2026 | **Duration:** 10 minutes

### Metadata

**Title:** Why Your Docker Setup is Probably Wrong (And How to Fix It)  
**Description Template:**

```
After deploying 12 production apps with Docker, I keep seeing the same 3 mistakes that cause hours of debugging. In this video, I'll show you exactly what they are and how to fix them.

🔧 What You'll Learn:
→ Multi-stage builds for smaller, secure images
→ The Docker Compose override pattern
→ Health checks that actually work
→ Production-ready Docker setup

📁 Resources:
• Complete code: [GitHub link]
• Docker templates: https://production-ready.dev/docker-template
• My production setup: [Link to your DOCKER_SETUP_GUIDE.md]

⏱️ Timestamps:
0:00 - Introduction
0:30 - Mistake #1: Single-stage Dockerfiles
3:30 - Mistake #2: No override pattern
6:30 - Mistake #3: Missing health checks
9:00 - Recap & Resources

🎓 Free Docker Setup Guide:
Get my complete production-ready Docker template → [Lead magnet link]

#Docker #DevOps #WebDevelopment #Programming #Tutorial
```

**Tags:** docker, docker compose, dockerfile, devops, web development, programming tutorial, docker tutorial, containerization, production deployment, clean architecture

---

### SCRIPT

#### INTRO (30 sec)

**[Visual: You at desk, Docker logo visible on screen behind you]**

> "Hey, I'm Mukudzei from NtuBuilds, and after deploying 12 production apps with Docker, I keep seeing the same mistakes that cost developers hours of debugging.
>
> In this video, I'll show you the 3 Docker setup mistakes I see in 90% of projects, and exactly how to fix them.
>
> By the end, you'll have a production-ready Docker setup that actually works in both development and deployment.
>
> Let's dive in."

**[Transition to screen recording]**

---

#### SECTION 1: Mistake #1 - The Monolithic Dockerfile (3 min)

**[Screen: Show VS Code with a typical Dockerfile]**

> "Alright, mistake number one: Using a single-stage Dockerfile.
>
> Here's what most developers do..."

**[Type out:]**

```dockerfile
FROM node:20
WORKDIR /app
COPY . .
RUN npm install
CMD ["npm", "start"]
```

> "Looks fine, right? Wrong. This has three problems:
>
> **Problem one:** Your production image includes dev dependencies. That's like shipping your code with your entire development environment.
>
> **Problem two:** No caching strategy. Every time you change one line of code, npm install runs again. On my last project, this added 3 minutes to every build.
>
> **Problem three:** Security. You're running as root, copying everything including sensitive files.
>
> Here's the fix..."

**[Type out multi-stage build:]**

```dockerfile
# Stage 1: Builder
FROM node:20-alpine AS builder
WORKDIR /opt/app

# Copy package files first (better caching)
COPY package*.json ./
RUN npm ci --only=production

# Copy source code
COPY src/ ./

# Stage 2: Runner
FROM node:20-alpine AS runner

# Create non-root user
RUN addgroup -g 1001 -S appuser && \
    adduser -S appuser -u 1001

WORKDIR /opt/app

# Copy only what's needed from builder
COPY --from=builder --chown=appuser:appuser /opt/app ./

# Switch to non-root
USER appuser

# Expose port
EXPOSE 3000

CMD ["node", "server/index.js"]
```

> "See the difference?
>
> **Builder stage:** Installs dependencies, copies source.  
> **Runner stage:** Only copies what's needed, runs as non-root user.
>
> My production images went from 800MB to 150MB with this change.
>
> Let me show you exactly how this works..."

**[Walk through each section with cursor highlights, explaining:]**

- Why alpine images (smaller)
- Why npm ci vs npm install (reproducible builds)
- Why --only=production (no dev dependencies)
- Why non-root user (security)
- Why separate COPY commands (layer caching)

---

#### SECTION 2: Mistake #2 - No Override Pattern (3 min)

**[Screen: Show docker-compose.yml file]**

> "Mistake number two: Putting development settings in your base compose file.
>
> Here's what I see all the time..."

**[Show bad example:]**

```yaml
# docker-compose.yml
services:
  api:
    image: myapp:latest
    ports:
      - "3000:3000" # ❌ Exposed in production?
    volumes:
      - ./src:/app/src # ❌ Source code mounted?
    environment:
      - NODE_ENV=development # ❌ Hardcoded?
```

> "This is dangerous because:
>
> **One:** You might accidentally deploy with exposed ports  
> **Two:** Development volumes can override production code  
> **Three:** Environment-specific settings are mixed together
>
> The fix? Use the override pattern."

**[Create two files side by side:]**

```yaml
# docker-compose.yml (BASE - environment agnostic)
services:
  api:
    build: ./api
    image: myapp:latest
    networks:
      - app_net
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:3000/health"]
      interval: 30s
```

```yaml
# docker-compose.override.yml (DEVELOPMENT only)
services:
  api:
    ports:
      - "3000:3000"
    volumes:
      - ./api/src:/opt/app/src:ro
    environment:
      - NODE_ENV=development
      - LOG_LEVEL=debug
```

> "When you run `docker compose up`, it automatically merges both files.
>
> In production? You don't have the override file, so none of those development settings apply.
>
> **Base file:** What you need everywhere  
> **Override file:** Development-only stuff
>
> I learned this the hard way when I exposed my database port in production. Don't be me."

**[Show terminal commands:]**

```bash
# Development (uses both files automatically)
docker compose up

# Production (base file only)
docker compose -f docker-compose.yml up

# Or create docker-compose.prod.yml for production overrides
docker compose -f docker-compose.yml -f docker-compose.prod.yml up
```

---

#### SECTION 3: Mistake #3 - Ignoring Health Checks (2.5 min)

**[Screen: Show unhealthy container logs]**

> "Mistake three: No health checks.
>
> Docker thinks your container is running, but your app is actually crashed. I've spent hours debugging 'working' containers that were actually broken.
>
> Here's what happens without health checks..."

**[Show docker ps output with 'Up' status but app is dead]**

```bash
$ docker ps
CONTAINER ID   STATUS
abc123         Up 5 minutes
```

> "The container is 'Up', but try hitting the API..."

**[Show curl command:]**

```bash
$ curl http://localhost:3000/api/users
curl: (7) Failed to connect to localhost port 3000
```

> "Dead. But Docker doesn't know because we never told it how to check.
>
> Here's the fix - add this to your Dockerfile:"

```dockerfile
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget -q --spider http://localhost:3000/health || exit 1
```

> "Let's break this down:
>
> **interval=30s:** Check every 30 seconds  
> **timeout=10s:** Fail if check takes longer than 10 seconds  
> **start-period=5s:** Give app 5 seconds to start before checking  
> **retries=3:** Mark unhealthy after 3 failed checks
>
> And create a simple health endpoint:"

**[Switch to code editor - show Express/Meteor example]**

```javascript
// Express
app.get("/health", (req, res) => {
  res.json({
    status: "healthy",
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
  });
});

// Or in Meteor
import { WebApp } from "meteor/webapp";

WebApp.connectHandlers.use("/health", (req, res) => {
  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(
    JSON.stringify({
      status: "healthy",
      uptime: process.uptime(),
    }),
  );
});
```

> "Now Docker actually knows if your app is working.
>
> Watch what happens when I restart..."

**[Show docker ps with 'healthy' status]**

```bash
$ docker ps
CONTAINER ID   STATUS
abc123         Up 5 minutes (healthy)
```

> "See? Now it says 'healthy'. And if your app crashes, Docker knows immediately and can restart it."

---

#### SECTION 4: Bonus - Quick Wins (1 min)

**[Screen: Split screen with code examples]**

> "Three quick bonus tips while I have you:
>
> **One:** Use .dockerignore file. Exclude node_modules, .git, tests from your build context."

```
# .dockerignore
node_modules
.git
.env
*.test.js
README.md
```

> "**Two:** Pin your base images to specific versions."

```dockerfile
# ❌ Don't do this
FROM node:20

# ✅ Do this
FROM node:20.11.1-alpine
```

> "**Three:** Add build metadata as labels."

```dockerfile
LABEL org.opencontainers.image.created="2026-04-01"
LABEL org.opencontainers.image.version="1.0.0"
LABEL org.opencontainers.image.source="https://github.com/you/repo"
```

---

#### RECAP & CTA (1 min)

**[Screen: Back to you on camera]**

> "Alright, quick recap:
>
> **Mistake one:** Single-stage Dockerfiles. Use multi-stage builds - smaller images, better security.
>
> **Mistake two:** Mixing environments. Use the override pattern - base file + environment-specific files.
>
> **Mistake three:** No health checks. Add them to every service - Docker needs to know your app is actually working.
>
> Fix these three things, and you'll avoid 90% of Docker headaches.
>
> I've put all the code from this video in the description, plus a complete Docker setup template you can download for free.
>
> If you want a complete guide to Docker for real projects, I'm actually creating a course on this. Link is in the description if you want early access.
>
> Hit subscribe if this was helpful - I post videos like this every Tuesday and Thursday.
>
> Got questions about your Docker setup? Drop them below and I'll answer.
>
> See you in the next one."

**[Screen: End card with subscribe button + next video thumbnail]**

---

### Post-Production Checklist

- [ ] Add cursor highlights when explaining code
- [ ] Zoom in on terminal commands (make text readable)
- [ ] Add "❌" and "✅" graphics for bad/good examples
- [ ] Background music: Low, subtle (35-40% volume)
- [ ] Color-code terminal output (green for success, red for errors)
- [ ] Add cards for lead magnet at 9:00 mark
- [ ] End screen: Subscribe button + related video

---

## VIDEO #2: "Clean Architecture in 10 Minutes (With Real Code)"

**Upload:** Thursday, April 3, 2026 | **Duration:** 10 minutes

### Metadata

**Title:** Clean Architecture in 10 Minutes (With Real Code Examples)  
**Description Template:**

```
Clean Architecture sounds complicated, but the core idea is simple. I'll explain it in 10 minutes using real code from a booking system I built—no theory, just implementation.

🏗️ What You'll Learn:
→ The 4 layers of Clean Architecture
→ Why dependencies flow inward
→ How to structure real projects
→ When to actually use this pattern

📁 Resources:
• Complete code example: [GitHub link]
• Project template: [Link]
• Clean Architecture checklist: [Lead magnet]

⏱️ Timestamps:
0:00 - The problem with messy code
1:30 - The 4 layers explained
3:00 - Domain layer (entities & business rules)
5:00 - Application layer (use cases)
6:30 - Infrastructure layer (databases & APIs)
8:00 - Presentation layer (HTTP/UI)
9:00 - When to use Clean Architecture

🎓 Free Project Template:
Download my Clean Architecture starter: [Link]

#CleanArchitecture #SoftwareArchitecture #WebDevelopment #Programming #NodeJS
```

---

### SCRIPT

#### INTRO (30 sec)

**[Visual: You at desk with architecture diagram on screen]**

> "Clean Architecture sounds complicated. Robert Martin wrote a whole book on it.
>
> But the core idea? Stupid simple.
>
> I'm going to explain it in 10 minutes using a real booking system I built, and you'll see exactly how to structure your next project.
>
> No theory. Just code.
>
> Let's go."

**[Transition to screen recording]**

---

#### SECTION 1: The Problem (1.5 min)

**[Screen: Show messy code in one giant file]**

> "Here's how most projects start..."

**[Show controller with everything mixed together:]**

```javascript
// BookingController.js - THE WRONG WAY
exports.createBooking = async (req, res) => {
  try {
    // Validation mixed with logic
    if (!req.body.serviceId) {
      return res.status(400).json({ error: "Missing serviceId" });
    }

    // Direct database query
    const service = await db
      .collection("services")
      .findOne({ _id: req.body.serviceId });

    // Business logic inline
    const discount = service.discount || 0;
    const price = service.price * (1 - discount);

    if (price < 0) {
      return res.status(400).json({ error: "Invalid price" });
    }

    // External API call
    const payment = await stripe.charges.create({
      amount: Math.round(price * 100),
      currency: "usd",
      source: req.body.paymentToken,
    });

    // Another database call
    const booking = await db.collection("bookings").insertOne({
      serviceId: req.body.serviceId,
      customerId: req.user.id,
      price: price,
      paymentId: payment.id,
      status: "confirmed",
      createdAt: new Date(),
    });

    // Email service
    await sendGrid.send({
      to: req.user.email,
      subject: "Booking Confirmed",
      text: `Your booking is confirmed. ID: ${booking.insertedId}`,
    });

    res.status(201).json({
      id: booking.insertedId,
      status: "confirmed",
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Something went wrong" });
  }
};
```

> "Look at this mess. We've got:
>
> - HTTP request handling
> - Input validation
> - Database queries
> - Business logic (price calculation)
> - External API calls (Stripe)
> - Another database write
> - Email sending
>
> All in one function!
>
> **What happens when:**
>
> - Stripe changes their API? You're editing this file.
> - We switch from MongoDB to PostgreSQL? You're editing this file.
> - We add a mobile app that needs the same booking logic? Copy-paste and pray.
> - You need to test the price calculation? Good luck mocking 5 dependencies.
>
> This is coupling hell. Everything depends on everything.
>
> Clean Architecture solves this."

---

#### SECTION 2: The Solution - 4 Layers (2 min)

**[Screen: Draw concentric circles with labels]**

> "Clean Architecture is about **layers**. Four of them.
>
> Think of it like layers of an onion..."

**[Draw diagram:]**

```
┌─────────────────────────────────────────┐
│  PRESENTATION (HTTP, UI, CLI)           │
│  ┌───────────────────────────────────┐  │
│  │  APPLICATION (Use Cases)          │  │
│  │  ┌─────────────────────────────┐  │  │
│  │  │  DOMAIN (Business Rules)    │  │  │
│  │  └─────────────────────────────┘  │  │
│  │      ↑                             │  │
│  │  INFRASTRUCTURE (DB, APIs, etc)   │  │
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

> "**Layer 1 - Domain (Center):** Your business entities and rules. No dependencies on anything. Pure JavaScript.
>
> **Layer 2 - Application:** Your use cases. Orchestrates domain entities. Uses interfaces, not implementations.
>
> **Layer 3 - Infrastructure:** Actual implementations. Databases, external APIs, file systems. Implements interfaces defined by inner layers.
>
> **Layer 4 - Presentation:** HTTP controllers, CLI commands, GraphQL resolvers. Whatever touches the outside world.
>
> **The golden rule:** Dependencies point inward.
>
> Domain knows about nothing.  
> Application knows about domain.  
> Infrastructure knows about domain (implements its interfaces).  
> Presentation knows about application and infrastructure (wires them together).
>
> This is called the **Dependency Rule**. Inner layers never import from outer layers. Ever.
>
> Let me show you the booking example refactored."

**[Show folder structure:]**

```
project/
├── domain/
│   ├── entities/
│   │   └── Booking.js
│   ├── value-objects/
│   │   └── Money.js
│   └── repositories/
│       └── IBookingRepository.js  (interface)
│
├── application/
│   └── use-cases/
│       └── CreateBookingUseCase.js
│
├── infrastructure/
│   ├── repositories/
│   │   └── MongoBookingRepository.js
│   └── adapters/
│       ├── StripeAdapter.js
│       └── SendGridAdapter.js
│
└── presentation/
    └── http/
        └── BookingController.js
```

> "We'll build this from the inside out. Domain first, presentation last."

---

#### SECTION 3: Domain Layer (2.5 min)

**[Screen: Create domain/entities/Booking.js]**

> "The domain layer is your business logic. It should read like a conversation with a domain expert.
>
> Here's the Booking entity:"

```javascript
// domain/entities/Booking.js

class Booking {
  constructor(props) {
    this.id = props.id;
    this.serviceId = props.serviceId;
    this.customerId = props.customerId;
    this.price = props.price; // Money value object
    this.status = props.status;
    this.createdAt = props.createdAt || new Date();
  }

  // Business rule: Can only cancel if not completed
  cancel() {
    if (this.status === "completed") {
      throw new DomainError("Cannot cancel completed booking");
    }

    if (this.status === "cancelled") {
      throw new DomainError("Booking already cancelled");
    }

    this.status = "cancelled";
  }

  // Business rule: Price must be positive
  static create(serviceId, customerId, price) {
    if (!price || price.amount <= 0) {
      throw new DomainError("Price must be positive");
    }

    return new Booking({
      id: null, // Will be set by repository
      serviceId,
      customerId,
      price,
      status: "pending",
      createdAt: new Date(),
    });
  }

  // Business rule: Can only complete if payment succeeded
  complete() {
    if (this.status !== "pending") {
      throw new DomainError("Can only complete pending bookings");
    }

    this.status = "completed";
  }
}

module.exports = Booking;
```

> "See? Pure business logic.
>
> - No database imports
> - No HTTP imports
> - No external dependencies
>
> Just rules about how bookings work in your business.
>
> **Business Rule 1:** Bookings must have positive prices.  
> **Business Rule 2:** You can't cancel completed bookings.  
> **Business Rule 3:** You can only complete pending bookings.
>
> These rules are true whether you're using MongoDB or PostgreSQL. Whether you're on web or mobile. Whether it's 2024 or 2034.
>
> That's the power of the domain layer - it captures the essence of your business."

---

[**Continue with remaining sections... This file is getting long. Should I:**

1. **Complete all 5 video scripts in this file** (will be ~8000 words)
2. **Create separate files for each video script** (5 files, more modular)
3. **Complete videos 1-2 here, create separate files for 3-5**]

Let me continue with a few more critical files, then ask your preference.
