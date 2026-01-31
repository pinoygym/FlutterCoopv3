---
description: Deploy Flutter Web App to Vercel
---

# Deploy Flutter App to Vercel

This workflow guides you through deploying your Flutter web application to Vercel.

## Prerequisites

- Vercel CLI installed (`npm i -g vercel`)
- Vercel account (sign up at https://vercel.com)
- Flutter web build completed

## Steps

### 1. Build the Flutter Web App

// turbo
```bash
flutter build web --release
```

This compiles your Flutter app to optimized web assets in the `build/web` directory.

### 2. Login to Vercel (if not already logged in)

```bash
vercel login
```

Follow the prompts to authenticate with your Vercel account.

### 3. Deploy to Vercel (Preview)

// turbo
```bash
vercel
```

This creates a preview deployment. The CLI will:
- Ask you to link to an existing project or create a new one
- Detect your project settings
- Deploy to a preview URL

### 4. Deploy to Production

```bash
vercel --prod
```

This deploys to your production domain.

## Configuration Files

- **vercel.json**: Configures build settings, routing, and headers
- **.vercelignore**: Specifies files to exclude from deployment

## Important Notes

1. **Environment Variables**: If your app uses `.env` files, you need to add environment variables in the Vercel dashboard:
   - Go to your project settings
   - Navigate to "Environment Variables"
   - Add your Supabase credentials and other secrets

2. **Custom Domain**: You can add a custom domain in the Vercel dashboard under "Domains"

3. **Automatic Deployments**: Connect your GitHub repository for automatic deployments on push

## Troubleshooting

- If build fails, check that all dependencies are in `pubspec.yaml`
- Ensure `.env` variables are set in Vercel dashboard
- Check Vercel build logs for specific errors

## Useful Commands

- `vercel --help`: Show all available commands
- `vercel ls`: List all deployments
- `vercel rm [deployment-url]`: Remove a deployment
- `vercel env`: Manage environment variables
