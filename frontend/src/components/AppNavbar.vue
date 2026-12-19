<script setup lang="ts">
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
</script>

<template>
  <header class="bg-base-100 shadow-sm">
    <nav class="navbar mx-auto w-full max-w-5xl flex-wrap items-center justify-between gap-2 px-3 sm:px-6">
      <RouterLink
        to="/"
        class="hanami-logo rounded-lg text-3xl leading-none font-black tracking-tight text-zinc-900 focus-visible:outline-2 focus-visible:outline-primary"
        aria-label="Hanami — главная"
      >
        hanami
      </RouterLink>

      <div class="ml-auto flex flex-wrap items-center justify-end gap-1 sm:gap-2">
        <!-- Material Icons Rounded, Google (Apache-2.0): https://github.com/google/material-design-icons -->
        <RouterLink
          to="/favorites"
          class="btn btn-ghost btn-circle"
          aria-label="Избранное"
          title="Избранное"
        >
          <svg viewBox="0 0 24 24" fill="currentColor" class="size-7" aria-hidden="true">
            <path d="M19.66 3.99c-2.64-1.8-5.9-.96-7.66 1.1-1.76-2.06-5.02-2.91-7.66-1.1-1.4.96-2.28 2.58-2.34 4.29-.14 3.88 3.3 6.99 8.55 11.76l.1.09c.76.69 1.93.69 2.69-.01l.11-.1c5.25-4.76 8.68-7.87 8.55-11.75-.06-1.7-.94-3.32-2.34-4.28zM12.1 18.55l-.1.1-.1-.1C7.14 14.24 4 11.39 4 8.5 4 6.5 5.5 5 7.5 5c1.54 0 3.04.99 3.57 2.36h1.87C13.46 5.99 14.96 5 16.5 5c2 0 3.5 1.5 3.5 3.5 0 2.89-3.14 5.74-7.9 10.05z" />
          </svg>
        </RouterLink>

        <RouterLink
          to="/listings/new"
          class="btn btn-ghost btn-circle text-primary"
          aria-label="Подать объявление"
          title="Подать объявление"
        >
          <svg viewBox="0 0 24 24" fill="currentColor" class="size-7" aria-hidden="true">
            <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm4 11h-3v3c0 .55-.45 1-1 1s-1-.45-1-1v-3H8c-.55 0-1-.45-1-1s.45-1 1-1h3V8c0-.55.45-1 1-1s1 .45 1 1v3h3c.55 0 1 .45 1 1s-.45 1-1 1z" />
          </svg>
        </RouterLink>

        <RouterLink
          v-if="auth.isAuthenticated"
          to="/profile"
          class="btn btn-ghost btn-circle"
          :aria-label="auth.fullName ? `Профиль ${auth.fullName}` : 'Профиль'"
          :title="auth.fullName || 'Профиль'"
        >
          <div class="avatar avatar-placeholder" aria-hidden="true">
            <div class="w-8 rounded-full bg-neutral text-neutral-content">
              <span class="text-sm font-semibold">
                {{ auth.fullName.trim().charAt(0).toUpperCase() || 'П' }}
              </span>
            </div>
          </div>
        </RouterLink>

        <RouterLink
          v-else
          to="/login"
          class="btn btn-ghost btn-circle"
          aria-label="Вход и регистрация"
          title="Вход и регистрация"
        >
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" class="size-7" aria-hidden="true">
            <circle cx="12" cy="8" r="3.5" />
            <path d="M5 20v-1a7 7 0 0 1 14 0v1" />
          </svg>
        </RouterLink>
      </div>
    </nav>
  </header>
</template>

<style scoped>
@font-face {
  font-family: 'Nunito Hanami';
  src: url('/fonts/nunito-hanami-900.woff2') format('woff2');
  font-style: normal;
  font-weight: 900;
  font-display: swap;
}

.hanami-logo {
  font-family: 'Nunito Hanami', ui-rounded, 'Arial Rounded MT Bold', sans-serif;
}
</style>
