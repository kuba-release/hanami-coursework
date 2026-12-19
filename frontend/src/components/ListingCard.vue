<script setup lang="ts">
import type { Listing } from '@/types/api'
import FavoriteButton from '@/components/FavoriteButton.vue'

defineProps<{
  listing: Listing
  showStatus?: boolean
}>()

const statuses = {
  active: { label: 'Опубликовано', badgeClass: 'badge-success' },
  pending: { label: 'На модерации', badgeClass: 'badge-warning' },
  closed: { label: 'Закрыто', badgeClass: 'badge-neutral' },
}
</script>

<template>
  <div class="relative min-w-0">
    <RouterLink
      :to="{ name: 'listing', params: { id: listing.id } }"
      class="card card-sm h-full bg-base-200 shadow"
    >
      <figure class="relative aspect-4/3 w-full shrink-0 overflow-hidden bg-base-300">
        <div
          v-if="listing.photos.length"
          class="absolute inset-0 grid-rows-[minmax(0,1fr)] overflow-hidden"
          :class="{ 'hover-gallery': listing.photos.length > 1 }"
        >
          <img
            v-for="photo in listing.photos"
            :key="photo.id"
            :src="photo.url"
            :alt="listing.title"
            class="h-full w-full min-h-0 min-w-0 object-cover"
          />
        </div>

        <span v-else class="text-sm opacity-60">Нет фото</span>

        <div v-if="showStatus" class="pointer-events-none absolute top-2 right-14 left-2 z-10">
          <span
            class="badge badge-xs h-auto min-h-5 max-w-full px-1.5 py-0.5 text-center leading-tight wrap-anywhere whitespace-normal shadow-sm sm:badge-sm sm:px-2"
            :class="statuses[listing.status].badgeClass"
          >
            {{ statuses[listing.status].label }}
          </span>
        </div>
      </figure>

      <div class="card-body gap-1">
        <div class="text-xl font-bold wrap-anywhere">
          {{ Number(listing.price).toLocaleString('ru-RU') }} ₽
        </div>
        <h2 class="line-clamp-2 min-h-10 text-sm leading-5 font-medium wrap-anywhere">
          {{ listing.title }}
        </h2>
        <time :datetime="listing.created_at" class="mt-auto text-xs opacity-60">
          {{ new Date(listing.created_at).toLocaleDateString('ru-RU') }}
        </time>
      </div>
    </RouterLink>

    <FavoriteButton :listing="listing" class="absolute right-2 top-2 z-10" />
  </div>
</template>
