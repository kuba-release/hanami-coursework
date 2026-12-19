<script setup lang="ts">
import { ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import type { Listing } from '@/types/api'
import http from '@/api/http'
import FavoriteButton from '@/components/FavoriteButton.vue'

const route = useRoute()
const auth = useAuthStore()

const listing = ref<Listing | null>(null)
const loading = ref(false)
const error = ref('')
const phoneVisible = ref(false)
const gallery = ref<HTMLDivElement | null>(null)
const activePhotoIndex = ref(0)

async function loadListing(id: string) {
  phoneVisible.value = false
  activePhotoIndex.value = 0
  loading.value = true
  error.value = ''

  try {
    const response = await http.get<Listing | null>(`/listings/${id}`)
    listing.value = response.data

    if (!listing.value) {
      error.value = 'Объявление не найдено'
    }
  } catch {
    error.value = 'Не удалось загрузить объявление'
  } finally {
    loading.value = false
  }
}

function updateActivePhoto() {
  if (!gallery.value?.clientWidth) return

  activePhotoIndex.value = Math.round(gallery.value.scrollLeft / gallery.value.clientWidth)
}

function movePhoto(direction: -1 | 1) {
  if (!gallery.value || !listing.value?.photos.length) return

  const count = listing.value.photos.length
  const nextIndex = (activePhotoIndex.value + direction + count) % count
  gallery.value.scrollTo({ left: nextIndex * gallery.value.clientWidth })
}

watch(
  () => route.params.id,
  (id) => loadListing(String(id)),
  { immediate: true },
)
</script>

<template>
  <div v-if="loading" class="skeleton h-96 w-full"></div>

  <div v-else-if="error" class="alert alert-error">
    {{ error }}
  </div>

  <div v-else-if="listing">
    <div class="breadcrumbs mb-4 text-sm">
      <ul>
        <li><RouterLink to="/">Главная</RouterLink></li>
        <li>{{ listing.title }}</li>
      </ul>
    </div>

    <div class="grid gap-8 md:grid-cols-3">
      <!-- Галерея -->
      <div class="min-w-0 md:col-span-2">
        <div v-if="listing.photos.length" class="relative">
          <div
            ref="gallery"
            class="carousel flex aspect-4/3 w-full rounded-box bg-base-200"
            @scroll="updateActivePhoto"
          >
            <div
              v-for="photo in listing.photos"
              :key="photo.id"
              class="carousel-item h-full w-full"
            >
              <img
                :src="photo.url"
                :alt="listing.title"
                class="h-full w-full object-contain"
              />
            </div>
          </div>

          <template v-if="listing.photos.length > 1">
            <button
              type="button"
              class="btn btn-circle absolute top-1/2 left-2 -translate-y-1/2 bg-base-100/90 shadow-md"
              aria-label="Предыдущее фото"
              @click="movePhoto(-1)"
            >
              ❮
            </button>
            <button
              type="button"
              class="btn btn-circle absolute top-1/2 right-2 -translate-y-1/2 bg-base-100/90 shadow-md"
              aria-label="Следующее фото"
              @click="movePhoto(1)"
            >
              ❯
            </button>
            <div class="absolute bottom-3 left-1/2 -translate-x-1/2 rounded-full bg-black/60 px-3 py-1 text-xs text-white">
              {{ activePhotoIndex + 1 }} / {{ listing.photos.length }}
            </div>
          </template>
        </div>

        <div
          v-else
          class="flex aspect-4/3 items-center justify-center rounded-box bg-base-200"
        >
          Нет фотографий
        </div>
      </div>

      <!-- Информация -->
      <div class="min-w-0 space-y-4">
        <h1 class="text-2xl font-bold wrap-anywhere">
          {{ listing.title }}
        </h1>

        <div class="flex flex-wrap items-center justify-between gap-3">
          <p class="min-w-0 text-3xl font-bold wrap-anywhere">
            {{ Number(listing.price).toLocaleString('ru-RU') }} ₽
          </p>
          <FavoriteButton :listing="listing" />
        </div>

        <span v-if="listing.status === 'pending'" class="badge badge-warning">
          На модерации
        </span>
        <span v-else-if="listing.status === 'closed'" class="badge badge-neutral">
          Закрыто
        </span>
        <span v-else class="badge badge-success">Опубликовано</span>

        <div v-if="listing.status === 'active' && listing.contact_phone" class="space-y-2">
          <button
            type="button"
            class="btn btn-success w-full"
            :aria-expanded="phoneVisible"
            @click="phoneVisible = !phoneVisible"
          >
            {{ phoneVisible ? 'Скрыть номер' : 'Позвонить' }}
          </button>

          <div v-if="phoneVisible" class="rounded-box bg-base-200 p-3" aria-live="polite">
            <p class="text-sm opacity-60">Телефон продавца</p>
            <p class="select-text break-all text-lg font-semibold">{{ listing.contact_phone }}</p>
          </div>
        </div>
        <p v-else-if="listing.status === 'active'" class="text-sm opacity-60">
          Телефон продавца пока не указан
        </p>

        <RouterLink
          v-if="auth.user?.id === listing.author_id"
          :to="{ name: 'listing-edit', params: { id: listing.id } }"
          class="btn btn-primary btn-sm w-full"
        >
          Редактировать
        </RouterLink>

        <p class="text-sm opacity-60">
          {{ new Date(listing.created_at).toLocaleDateString('ru-RU') }}
        </p>
      </div>
    </div>

    <div class="divider"></div>

    <h2 class="mb-3 text-xl font-bold">Описание</h2>

    <p class="wrap-anywhere whitespace-pre-line">
      {{ listing.description }}
    </p>
    <p>Продавец: {{ listing.author?.name }}</p>

  </div>
</template>
