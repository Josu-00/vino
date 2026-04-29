# vino

A web application built with **Laravel 12**, **Inertia.js**, **React 19**, and **TypeScript**.

## Tech Stack

| Layer       | Technology                                      |
|-------------|-------------------------------------------------|
| Backend     | PHP 8.2+, Laravel 12, Laravel Fortify           |
| Frontend    | React 19, TypeScript, Vite 7                    |
| Routing     | Inertia.js v2 (no separate API layer needed)    |
| Styling     | Tailwind CSS v4, shadcn/ui, Radix UI            |
| Testing     | Pest 3 (PHP), ESLint + TypeScript type checking |
| Storage     | Cloudinary, Google Cloud Storage                |
| Auth        | Laravel Fortify                                 |

## Requirements

- PHP 8.2+ with extensions: `pdo`, `pdo_sqlite` (or `pdo_mysql`), `mbstring`, `zip`
- [Composer](https://getcomposer.org) v2
- Node.js 22+ and npm
- SQLite (default for local dev) or MySQL/PostgreSQL

## Setup

```bash
# 1. Clone the repository
git clone https://github.com/Josu-00/vino.git
cd vino

# 2. Copy environment file and generate app key
cp .env.example .env
php artisan key:generate

# 3. Run database migrations
php artisan migrate

# 4. Install PHP dependencies
composer install

# 5. Install Node dependencies
npm install
```

> **Note:** `.env.example` is pre-configured to use SQLite (`DB_CONNECTION=sqlite`) for local development. No external database setup is required out of the box.

## Development

```bash
# Start all dev processes (Laravel server + Vite HMR + queue worker)
composer dev

# Or start frontend only
npm run dev
```

## Running Tests

```bash
# PHP tests (Pest)
composer test
# or
php artisan test

# Frontend lint + TypeScript type check
npm run lint
npm run types
```

## Docker

Build and run the application in a container:

```bash
# Build the image (includes frontend asset compilation)
docker build -t vino .

# Run the container
docker run --rm -p 8000:8000 \
  -e APP_KEY=base64:your_key_here \
  -e APP_ENV=production \
  -e DB_CONNECTION=sqlite \
  vino
```

The app will be available at `http://localhost:8000`.

> **Environment variables:** Pass all required `.env` values as `-e` flags or via a `.env` file with `--env-file .env`.

## License

This project is open-sourced under the [MIT license](LICENSE).
