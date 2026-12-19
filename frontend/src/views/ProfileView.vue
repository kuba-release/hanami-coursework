<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { getErrorMessage } from '@/utils/errors'
import ListingCard from '@/components/ListingCard.vue'
import http from '@/api/http'
import type { Listing } from '@/types/api'

const auth = useAuthStore()
const router = useRouter()

const listings = ref<Listing[]>([])
const loading = ref(false)
const error = ref('')

async function loadListings() {
  loading.value = true

  try {
    const response = await http.get<Listing[]>('/listings/my')
    listings.value = response.data
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    loading.value = false
  }
}

function logout() {
  auth.logout()
  router.push('/login')
}

onMounted(loadListings)
</script>

<template>
  <div class="space-y-8">
    <h1 class="text-3xl font-bold">Личный кабинет</h1>

    <!-- Информация о пользователе -->
    <div class="card bg-base-200 shadow-sm">
      <div class="card-body">
        <div class="flex flex-wrap items-center gap-4">
          <div class="avatar avatar-placeholder">
            <div class="w-16 rounded-full bg-neutral text-neutral-content">
              <span class="text-2xl">
                {{ auth.user?.name?.slice(0, 1) }}
              </span>
            </div>
          </div>

          <div class="min-w-0">
            <h2 class="text-xl font-bold">
              {{ auth.user?.name }}
            </h2>
            <p class="break-all opacity-60">{{ auth.user?.email }}</p>
          </div>

          <div class="flex w-full flex-wrap items-center gap-2 sm:ml-auto sm:w-auto">
            <RouterLink v-if="auth.hasRole('moderator')" to="/moderation" class="btn btn-outline">
              Модерация
            </RouterLink>
            <button type="button" class="btn btn-error btn-outline" @click="logout">
              Выйти
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Мои объявления -->
    <div class="flex flex-wrap items-center justify-between gap-3">
      <h2 class="text-2xl font-bold">Мои объявления</h2>

      <RouterLink to="/listings/new" class="btn btn-primary">
        Подать объявление
      </RouterLink>
    </div>

    <div v-if="loading" class="loading loading-spinner"></div>

    <div v-else-if="error" class="alert alert-error">
      {{ error }}
    </div>

    <p v-else-if="!listings.length" class="opacity-60">
      У вас пока нет объявлений
    </p>

    <div v-else class="grid grid-cols-2 gap-3 sm:grid-cols-3 sm:gap-4 lg:grid-cols-4">
      <div v-for="listing in listings" :key="listing.id">
        <ListingCard :listing="listing" show-status />

        <div
          v-if="listing.status === 'closed' && listing.rejection_reason"
          class="mt-2 rounded-box bg-base-200 p-3 text-sm"
        >
          <p class="font-semibold text-error">Причина отклонения</p>
          <p class="mt-1 whitespace-pre-wrap break-words">{{ listing.rejection_reason }}</p>
        </div>
        <RouterLink
          v-if="auth.user?.id === listing.author_id"
          :to="{ name: 'listing-edit', params: { id: listing.id } }"
          class="btn btn-primary btn-sm mt-3 w-full"
        >
          Редактировать
        </RouterLink>
      </div>
    </div>
  </div>
</template>
