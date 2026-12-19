<script setup lang="ts">
import type { Category } from '@/types/api'

defineProps<{
  category: Category
  selected: boolean
  compact?: boolean
}>()

const emit = defineEmits<{
  select: []
}>()
</script>

<template>
  <button
    type="button"
    class="relative isolate flex w-full items-start overflow-hidden rounded-2xl bg-base-200 p-3 text-left transition-colors hover:bg-base-300 lg:p-4"
    :class="[
      compact ? 'min-h-28 lg:min-h-24' : 'min-h-32 sm:min-h-36 lg:min-h-28',
      { 'pb-20 sm:pb-24 lg:pb-4': category.image_url, 'ring-2 ring-primary': selected },
    ]"
    :aria-pressed="selected"
    @click="emit('select')"
  >
    <span
      class="relative z-10 block w-full break-words text-sm font-medium sm:text-base"
      :class="{ 'lg:max-w-[55%]': category.image_url }"
    >
      {{ category.name }}
    </span>

    <img
      v-if="category.image_url"
      :src="category.image_url"
      alt=""
      class="pointer-events-none absolute bottom-0 right-0 h-16 w-[70%] object-contain object-right-bottom sm:h-20 lg:h-full lg:w-[60%]"
    />
  </button>
</template>
