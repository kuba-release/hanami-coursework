<script setup lang="ts">
import AppNavbar from './components/AppNavbar.vue'
// import AppFooter from './components/AppFooter.vue'
</script>

<template>
  <div class="flex min-h-screen flex-col">
    <AppNavbar />
    <main class="mx-auto w-full max-w-5xl flex-1 p-3 sm:p-6">
      <RouterView />
    </main>
    <AppFooter />
  </div>
</template>
