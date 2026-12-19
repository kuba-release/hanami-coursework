<script setup lang="ts">
import { onMounted } from 'vue'
import { useFavoritesStore } from '@/stores/favorites'
import ListingCard from '@/components/ListingCard.vue'

const favorites = useFavoritesStore()

onMounted(() => {
  void favorites.loadFavorites()
})
</script>

<template>
  <div class="space-y-6">
    <h1 class="text-3xl font-bold">Избранное</h1>

    <span v-if="favorites.loading" class="loading loading-spinner"></span>

    <div v-else-if="favorites.error" class="alert alert-error">
      {{ favorites.error }}
      <button class="btn btn-sm" @click="favorites.loadFavorites()">
        Повторить
      </button>
    </div>

    <div v-else-if="!favorites.listings.length" class="space-y-4">
      <p class="opacity-60">У вас пока нет избранных объявлений</p>
      <RouterLink to="/" class="btn btn-primary">Перейти в каталог</RouterLink>
    </div>

    <div v-else class="grid grid-cols-2 gap-3 sm:grid-cols-3 sm:gap-4 lg:grid-cols-4">
      <div v-for="listing in favorites.listings" :key="listing.id">
        <ListingCard :listing="listing" />
        <span v-if="listing.status !== 'active'" class="badge badge-neutral mt-2">
          {{ listing.status === 'pending' ? 'На модерации' : 'Закрыто' }}
        </span>
      </div>
    </div>
  </div>
</template>
