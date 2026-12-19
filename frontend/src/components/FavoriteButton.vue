<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { useFavoritesStore } from '@/stores/favorites'
import { getErrorMessage } from '@/utils/errors'
import type { Listing } from '@/types/api'

const props = defineProps<{
  listing: Listing
}>()

const auth = useAuthStore()
const favorites = useFavoritesStore()
const router = useRouter()
const error = ref('')

async function toggleFavorite() {
  error.value = ''

  if (!auth.isAuthenticated) {
    await router.push('/login')
    return
  }

  try {
    await favorites.toggle(props.listing)
  } catch (e) {
    error.value = getErrorMessage(e)
  }
}
</script>

<template>
  <div
    v-if="listing.status === 'active' || favorites.isFavorite(listing.id)"
    class="flex flex-col items-center gap-1"
  >
    <button
      type="button"
      class="btn btn-circle bg-base-100 text-2xl shadow-sm"
      :class="{ 'text-error': favorites.isFavorite(listing.id) }"
      :disabled="favorites.loading || favorites.isBusy(listing.id)"
      :aria-pressed="favorites.isFavorite(listing.id)"
      :aria-label="favorites.isFavorite(listing.id)
        ? 'Удалить из избранного'
        : 'Добавить в избранное'"
      @click.stop.prevent="toggleFavorite"
    >
      {{ favorites.isFavorite(listing.id) ? '♥' : '♡' }}
    </button>

    <p v-if="error" class="rounded-box bg-base-100 px-2 py-1 text-error text-xs" role="alert">
      {{ error }}
    </p>
  </div>
</template>
