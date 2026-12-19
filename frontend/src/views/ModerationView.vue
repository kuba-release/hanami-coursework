<script setup lang="ts">
import { onMounted, ref } from 'vue'
import type { Listing } from '@/types/api'
import { getErrorMessage } from '@/utils/errors'
import http from '@/api/http'
import ListingCard from '@/components/ListingCard.vue'
import CategoryManager from '@/components/CategoryManager.vue'

const listings = ref<Listing[]>([])
const error = ref('')
const loading = ref(false)
const rejectionReasons = ref<Record<number, string>>({})
const moderatingIds = ref<number[]>([])

async function loadListings() {
  loading.value = true

  try {
    const response = await http.get<Listing[]>('/listings/moderation')
    listings.value = response.data
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    loading.value = false
  }
}

async function moderate(id: number, status: 'active' | 'closed') {
  if (moderatingIds.value.includes(id)) return

  error.value = ''
  const reason = rejectionReasons.value[id]?.trim() ?? ''

  if (status === 'closed' && !reason) {
    error.value = 'Укажите причину отклонения'
    return
  }

  moderatingIds.value.push(id)

  try {
    await http.patch(`/listings/${id}/moderation`, {
      status,
      reason: status === 'closed' ? reason : undefined,
    })

    listings.value = listings.value.filter(listing => listing.id !== id)
    delete rejectionReasons.value[id]
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    moderatingIds.value = moderatingIds.value.filter(item => item !== id)
  }
}

onMounted(loadListings)
</script>

<template>
  <div class="space-y-6">
    <h1 class="text-3xl font-bold">Панель модератора</h1>

    <CategoryManager />

    <h2 class="text-xl font-bold">Объявления на модерации</h2>

    <p v-if="error" class="alert alert-error">{{ error }}</p>

    <span v-if="loading" class="loading loading-spinner"></span>

    <p v-else-if="!listings.length && !error">
      Нет объявлений на модерации
    </p>

    <div v-else-if="listings.length" class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
      <div v-for="listing in listings" :key="listing.id">
        <ListingCard :listing="listing" />

        <label class="mt-3 block">
          <span class="mb-1 block text-sm font-medium">Причина отклонения</span>
          <textarea
            v-model="rejectionReasons[listing.id]"
            class="textarea w-full"
            placeholder="Укажите, что нужно исправить"
            maxlength="500"
            rows="3"
            :disabled="moderatingIds.includes(listing.id)"
          ></textarea>
        </label>

        <div class="mt-2 flex flex-wrap gap-2">
          <button
            class="btn btn-success btn-sm"
            :disabled="moderatingIds.includes(listing.id)"
            @click="moderate(listing.id, 'active')"
          >
            Одобрить
          </button>

          <button
            class="btn btn-error btn-sm"
            :disabled="moderatingIds.includes(listing.id) || !rejectionReasons[listing.id]?.trim()"
            @click="moderate(listing.id, 'closed')"
          >
            Отклонить
          </button>
        </div>
      </div>
    </div>
  </div>
</template>
