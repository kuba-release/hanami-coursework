<script setup lang="ts">
import { computed } from 'vue'
import type { Category } from '@/types/api'
import CategoryTile from '@/components/CategoryTile.vue'

const props = defineProps<{
  categories: Category[]
}>()

const selectedId = defineModel<number | null>({ required: true })

const selectedPath = computed(() => {
  const categoriesById = new Map(props.categories.map(category => [category.id, category]))
  const path: Category[] = []
  const visited = new Set<number>()
  let category = selectedId.value === null ? undefined : categoriesById.get(selectedId.value)

  while (category && !visited.has(category.id)) {
    visited.add(category.id)
    path.unshift(category)
    category = category.parent_id === null ? undefined : categoriesById.get(category.parent_id)
  }

  return path
})

const visibleCategories = computed(() => {
  const selected = selectedPath.value.at(-1)

  if (selected) {
    const children = props.categories.filter(category => category.parent_id === selected.id)
    if (children.length) return children
  }

  return props.categories.filter(category => category.parent_id === (selected?.parent_id ?? null))
})

</script>

<template>
  <div class="space-y-3">
    <nav v-if="selectedPath.length" aria-label="Путь категории" class="flex flex-wrap items-center gap-2 text-sm">
      <button type="button" class="btn btn-ghost btn-sm" @click="selectedId = null">
        Все категории
      </button>

      <template v-for="category in selectedPath" :key="category.id">
        <span class="opacity-40" aria-hidden="true">/</span>
        <span v-if="category.id === selectedId" class="font-semibold" aria-current="location">
          {{ category.name }}
        </span>
        <button v-else type="button" class="btn btn-ghost btn-sm" @click="selectedId = category.id">
          {{ category.name }}
        </button>
      </template>
    </nav>

    <div class="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
      <CategoryTile
        v-for="category in visibleCategories"
        :key="category.id"
        :category="category"
        :selected="selectedId === category.id"
        @select="selectedId = selectedId === category.id ? category.parent_id : category.id"
      />
    </div>
  </div>
</template>
