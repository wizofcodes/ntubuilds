# Module 11: Google Cloud Run Deployment

> **Evergreen rating:** ★★★★☆ — Serverless container deployment is the direction the industry is heading. GCP specifics may shift, but the container-based deployment model and the DevOps principles apply to any cloud provider.

---

## Why This Module Matters

Google Cloud Run closes the loop from "containerized app on my machine" to "containerized app serving real users." It's the simplest path from Docker to production — no Kubernetes cluster management, no server provisioning. Developers who understand Cloud Run can deploy anything that runs in a container, and the concepts transfer directly to AWS Fargate, Azure Container Apps, or any future serverless container platform.

---

## Core Concepts to Teach

### 1. Cloud Run Mental Model

**What it is:** Serverless containers. You give it a Docker image, it runs it, scales it, and gives you a URL.

**Key properties:**

- Request-based billing (pay per request, not per hour)
- Scales to zero when idle ($0 when nobody's using it)
- Scales up automatically under load
- Each "revision" is an immutable deployment
- HTTPS by default with managed certificates

**Cost advantage for small projects:**

```
Traditional VPS:                  $5-20/month (even idle)
Cloud Run (low traffic):          $0-2/month
Cloud Run (moderate traffic):     $5-15/month
Cloud Run (high traffic):         Scales with usage
```

**Teaching point:** For side projects and early-stage apps, Cloud Run is nearly free. You don't pay for idle time.

---

### 2. From Docker to Cloud Run

**Local to production in 3 commands:**

```bash
# Build the image
docker build -t gcr.io/PROJECT_ID/myapp:v1 .

# Push to Google Container Registry
docker push gcr.io/PROJECT_ID/myapp:v1

# Deploy to Cloud Run
gcloud run deploy myapp \
  --image gcr.io/PROJECT_ID/myapp:v1 \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated
```

**What changes from local Docker:**
| Local | Cloud Run |
|-------|-----------|
| `docker compose up` | `gcloud run deploy` |
| `localhost:3000` | `https://myapp-abc123.run.app` |
| Volumes for persistence | Cloud SQL / Cloud Storage |
| `.env` file | Secret Manager |
| Manual restart | Auto-restart, auto-scale |

**Teaching point:** If your app runs in Docker locally, it runs on Cloud Run. The Dockerfile IS your deployment config.

---

### 3. CI/CD Pipeline with Cloud Build

**Complete automated pipeline:**

```yaml
# cloudbuild.yaml
steps:
  # Run tests
  - name: "node:20-alpine"
    entrypoint: npm
    args: ["ci"]
  - name: "node:20-alpine"
    entrypoint: npm
    args: ["test"]

  # Build Docker image
  - name: "gcr.io/cloud-builders/docker"
    args:
      - "build"
      - "-t"
      - "gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA"
      - "-t"
      - "gcr.io/$PROJECT_ID/myapp:latest"
      - "."

  # Push image
  - name: "gcr.io/cloud-builders/docker"
    args: ["push", "gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA"]

  # Deploy to Cloud Run
  - name: "gcr.io/google.com/cloudsdktool/cloud-sdk"
    args:
      - "run"
      - "deploy"
      - "myapp"
      - "--image=gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA"
      - "--region=us-central1"
      - "--platform=managed"

images:
  - "gcr.io/$PROJECT_ID/myapp:$COMMIT_SHA"
  - "gcr.io/$PROJECT_ID/myapp:latest"
```

**Trigger setup:**

```bash
gcloud builds triggers create github \
  --repo-name=myapp \
  --branch-pattern="^main$" \
  --build-config=cloudbuild.yaml
```

**Teaching points:**

- Push to `main` → tests → build → deploy (fully automated)
- Images tagged with commit SHA for traceability
- Rollback = redeploy previous image SHA
- Cloud Build has a free tier (120 build-minutes/day)

---

### 4. Database: Cloud SQL

**Connecting Cloud Run to Cloud SQL (PostgreSQL):**

```yaml
# Deploy with Cloud SQL connection
gcloud run deploy myapp \
--image gcr.io/PROJECT_ID/myapp:latest \
--add-cloudsql-instances PROJECT_ID:REGION:INSTANCE_NAME \
--set-env-vars INSTANCE_CONNECTION_NAME=PROJECT_ID:REGION:INSTANCE_NAME
```

```typescript
// infrastructure/persistence/database.ts
import { Pool } from "pg";

const pool = new Pool({
  host:
    process.env.DB_HOST || "/cloudsql/" + process.env.INSTANCE_CONNECTION_NAME,
  database: process.env.DB_NAME,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  max: 5, // Cloud Run concurrency-aware
});
```

**Teaching points:**

- Cloud SQL Proxy handles authentication (no public IP needed)
- Connection pooling matters — Cloud Run instances share pool
- Set `max` connections based on Cloud Run max concurrency
- For Meteor + MongoDB: use MongoDB Atlas instead of Cloud SQL

**MongoDB Atlas alternative (for Meteor stack):**

```typescript
// infrastructure/meteor/database.ts
// Meteor connects to MongoDB via MONGO_URL env var
// Set MONGO_URL in Cloud Run to Atlas connection string
```

---

### 5. Secrets & Environment Management

**Using Secret Manager:**

```bash
# Create secrets
echo -n "my-database-password" | \
  gcloud secrets create db-password --data-file=-

# Grant Cloud Run access
gcloud secrets add-iam-policy-binding db-password \
  --member=serviceAccount:SERVICE_ACCOUNT \
  --role=roles/secretmanager.secretAccessor

# Deploy with secrets mounted as env vars
gcloud run deploy myapp \
  --image gcr.io/PROJECT_ID/myapp:latest \
  --set-secrets DB_PASSWORD=db-password:latest
```

**Multi-environment pattern:**

```bash
# Secrets per environment
gcloud secrets create db-password-dev --data-file=-
gcloud secrets create db-password-staging --data-file=-
gcloud secrets create db-password-prod --data-file=-

# Deploy to staging
gcloud run deploy myapp-staging \
  --set-secrets DB_PASSWORD=db-password-staging:latest

# Deploy to production
gcloud run deploy myapp-prod \
  --set-secrets DB_PASSWORD=db-password-prod:latest
```

**Teaching points:**

- Never put secrets in environment variables in Cloud Console UI (visible in revision details)
- Secret Manager versions secrets — easy rotation
- IAM controls which services can access which secrets
- Use separate Cloud Run services for staging vs production

---

### 6. Scaling & Cost Optimization

**Key levers:**

```bash
gcloud run deploy myapp \
  --min-instances 0 \        # Scale to zero (saves money)
  --max-instances 10 \       # Cap costs
  --concurrency 80 \         # Requests per instance
  --cpu 1 \                  # vCPUs
  --memory 512Mi \           # RAM
  --timeout 300              # Request timeout (seconds)
```

**Cost optimization strategies:**
| Strategy | Savings | Trade-off |
|----------|---------|-----------|
| `--min-instances 0` | Pay nothing when idle | Cold start latency (~2-5s) |
| `--min-instances 1` | No cold starts | ~$15-30/month baseline |
| `--concurrency 80` (default) | Fewer instances needed | Higher memory per instance |
| `--cpu-throttling` | CPU only billed during requests | Background tasks may be slow |

**Teaching points:**

- Start with `min-instances 0` for side projects
- Bump to `min-instances 1` when you have paying users
- Monitor with Cloud Run metrics dashboard
- The $0-7/month sweet spot: zero min instances + moderate traffic
- Cold start mitigation: keep images small (alpine), minimize startup work

---

### 7. Custom Domains & SSL

```bash
# Map custom domain
gcloud run domain-mappings create \
  --service myapp \
  --domain app.myproject.com \
  --region us-central1

# DNS: Add the CNAME record shown in output to your domain registrar
```

**Teaching points:**

- Cloud Run provides managed SSL certificates (free, auto-renewed)
- Custom domains require DNS verification
- Multiple domains can point to the same service
- Consider Cloud Load Balancer for CDN + advanced routing (adds cost)

---

### 8. Monitoring & Logging

**Built-in observability:**

```typescript
// Structured logging (Cloud Logging picks this up automatically)
console.log(
  JSON.stringify({
    severity: "INFO",
    message: "Project created",
    projectId: project.id,
    userId: user.id,
    latencyMs: Date.now() - startTime,
  }),
);
```

**Key metrics to monitor:**

- Request latency (p50, p95, p99)
- Error rate (4xx, 5xx)
- Instance count (scaling behavior)
- Memory utilization (right-size instances)
- Cold start frequency

**Teaching points:**

- Cloud Run logs to Cloud Logging automatically (stdout/stderr)
- Structured JSON logs enable filtering and alerting
- Set up error alerting: notify on 5xx spike
- Trace requests end-to-end with Cloud Trace (add trace headers)

---

## Exercises for Viewers

1. **First Deployment:** Dockerize a simple Express/Meteor app and deploy to Cloud Run. Verify the HTTPS URL works.
2. **CI/CD Pipeline:** Set up Cloud Build trigger — push to `main`, verify auto-deployment.
3. **Secret Rotation:** Create a secret, deploy with it, then rotate the secret and redeploy.
4. **Cost Analysis:** Deploy with `min-instances 0`, send 100 requests with `hey` or `ab`, check Cloud Run billing dashboard.
5. **Rollback Drill:** Deploy a broken version, then rollback to previous revision using `gcloud run services update-traffic`.

---

## Common Mistakes & How to Avoid Them

| Mistake                          | Why It Happens     | Fix                                                   |
| -------------------------------- | ------------------ | ----------------------------------------------------- |
| Hardcoding secrets in Dockerfile | Quick and dirty    | Use Secret Manager + `--set-secrets`                  |
| Not setting `--max-instances`    | Forgot about it    | Always cap to prevent surprise bills                  |
| Using SQLite on Cloud Run        | Works locally      | Cloud Run is stateless — use Cloud SQL or external DB |
| Ignoring cold starts             | Not visible in dev | Test with `min-instances 0`, measure real latency     |
| Building images on Cloud Run     | Seems logical      | Build in CI (Cloud Build), deploy the image           |
| Public database access           | Easier to set up   | Use Cloud SQL Proxy or VPC connector                  |
