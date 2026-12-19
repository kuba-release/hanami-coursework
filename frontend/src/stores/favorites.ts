import { ref, watch } from 'vue'
import { defineStore } from 'pinia'
import { useAuthStore } from '@/stores/auth'
import { getErrorMessage } from '@/utils/errors'
import type { Listing } from '@/types/api'
import http from '@/api/http'

export const useFavoritesStore = defineStore('favorites', () => {
  const auth = useAuthStore()

  const listings = ref<Listing[]>([])
  const loading = ref(false)
  const loaded = ref(false)
  const error = ref('')
  const pendingIds = ref<number[]>([])

  let sessionVersion = 0

  function isFavorite(id: number) {
    return listings.value.some(listing => listing.id === id)
  }

  function isBusy(id: number) {
    return pendingIds.value.includes(id)
  }

  async function loadFavorites() {
    if (!auth.user || loading.value || pendingIds.value.length) return

    const version = sessionVersion
    loading.value = true
    error.value = ''

    try {
      const response = await http.get<Listing[]>('/favorites')

      if (version === sessionVersion) {
        listings.value = response.data
        loaded.value = true
      }
    } catch (e) {
      if (version === sessionVersion) {
        error.value = getErrorMessage(e)
      }
    } finally {
      if (version === sessionVersion) {
        loading.value = false
      }
    }
  }

  async function toggle(listing: Listing) {
    if (!auth.user || isBusy(listing.id) || loading.value) return

    const version = sessionVersion

    if (!loaded.value) {
      await loadFavorites()

      if (version !== sessionVersion) return

      if (!loaded.value) {
        throw new Error(error.value || 'Не удалось загрузить избранное')
      }
    }

    if (isBusy(listing.id)) return

    pendingIds.value.push(listing.id)

    try {
      if (isFavorite(listing.id)) {
        await http.delete(`/favorites/${listing.id}`)

        if (version === sessionVersion) {
          listings.value = listings.value.filter(item => item.id !== listing.id)
        }
      } else {
        await http.post(`/favorites/${listing.id}`)

        if (version === sessionVersion) {
          listings.value.unshift(listing)
        }
      }
    } finally {
      if (version === sessionVersion) {
        pendingIds.value = pendingIds.value.filter(id => id !== listing.id)
      }
    }
  }

  watch(
    () => auth.user?.id,
    () => {
      sessionVersion++
      listings.value = []
      pendingIds.value = []
      error.value = ''
      loaded.value = false
      loading.value = false

      if (auth.user) {
        void loadFavorites()
      }
    },
    { immediate: true, flush: 'sync' },
  )

  return {
    listings,
    loading,
    error,
    isFavorite,
    isBusy,
    loadFavorites,
    toggle,
  }
})
