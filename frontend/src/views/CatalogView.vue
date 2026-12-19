<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import CategoryTiles from '@/components/CategoryTiles.vue'
import ListingCard from '@/components/ListingCard.vue'
import http from '@/api/http'
import type { Category, Listing, ListingPage, ListingQuery, ListingSort } from '@/types/api'
import type { CatalogFilters } from '@/types/catalog'
import { getErrorMessage } from '@/utils/errors'

const route = useRoute()
const router = useRouter()
const PAGE_SIZE = 20

const categories = ref<Category[]>([])
const listings = ref<Listing[]>([])
const total = ref(0)
const totalPages = ref(0)
const loading = ref(true)
const error = ref('')
const categoryError = ref('')
const filterError = ref('')

const filters = reactive<CatalogFilters>({
  categoryId: null,
  search: '',
  minPrice: '',
  maxPrice: '',
  sort: 'newest',
  page: 1,
})

const visiblePages = computed(() => {
  const count = Math.min(5, totalPages.value)
  const start = Math.max(1, Math.min(filters.page - 2, totalPages.value - count + 1))

  return Array.from({ length: count }, (_, index) => start + index)
})

const firstResult = computed(() => (filters.page - 1) * PAGE_SIZE + 1)
const lastResult = computed(() => Math.min(total.value, firstResult.value + listings.value.length - 1))

const sortOptions: { value: ListingSort; label: string }[] = [
  { value: 'newest', label: 'Сначала новые' },
  { value: 'oldest', label: 'Сначала старые' },
  { value: 'price_asc', label: 'Сначала дешевле' },
  { value: 'price_desc', label: 'Сначала дороже' },
  { value: 'name_asc', label: 'По названию А–Я' },
  { value: 'name_desc', label: 'По названию Я–А' },
]

let activeRequest: AbortController | undefined

function readQueryString(value: unknown) {
  return typeof value === 'string' ? value : ''
}

function readPrice(value: unknown): number | '' {
  const raw = readQueryString(value).trim()
  const number = Number(raw)
  return raw && Number.isFinite(number) ? number : ''
}

function readFiltersFromRoute() {
  const categoryId = Number(readQueryString(route.query.categoryId))
  const page = Number(readQueryString(route.query.page))

  filters.categoryId = Number.isInteger(categoryId) && categoryId > 0 ? categoryId : null
  filters.search = readQueryString(route.query.search)
  filters.minPrice = readPrice(route.query.minPrice)
  filters.maxPrice = readPrice(route.query.maxPrice)
  filters.sort = sortOptions.find(option => option.value === route.query.sort)?.value ?? 'newest'
  filters.page = Number.isInteger(page) && page >= 1 && page <= 2_147_483_647 ? page : 1
  filterError.value = ''
}

function getListingQuery(): ListingQuery {
  return {
    categoryId: filters.categoryId ?? undefined,
    search: filters.search.trim() || undefined,
    minPrice: filters.minPrice === '' ? undefined : filters.minPrice,
    maxPrice: filters.maxPrice === '' ? undefined : filters.maxPrice,
    sort: filters.sort === 'newest' ? undefined : filters.sort,
    page: filters.page,
    limit: PAGE_SIZE,
  }
}

async function loadListings(query: ListingQuery) {
  activeRequest?.abort()
  const controller = new AbortController()
  activeRequest = controller

  loading.value = true
  error.value = ''

  try {
    const response = await http.get<ListingPage>('/listings', {
      params: query,
      signal: controller.signal,
    })

    if (!controller.signal.aborted) {
      const { items, total: count, pages, page } = response.data
      const lastPage = Math.max(1, pages)

      if (page > lastPage) {
        await router.replace({ query: { ...route.query, page: lastPage === 1 ? undefined : lastPage } })
        return
      }

      listings.value = items
      total.value = count
      totalPages.value = pages
    }
  } catch (e) {
    if (!controller.signal.aborted) {
      error.value = getErrorMessage(e)
    }
  } finally {
    if (!controller.signal.aborted) {
      loading.value = false
    }
  }
}

async function applyFilters() {
  filterError.value = ''

  if (
    filters.minPrice !== '' && filters.maxPrice !== '' &&
    filters.minPrice > filters.maxPrice
  ) {
    filterError.value = 'Минимальная цена не может превышать максимальную'
    return
  }

  filters.page = 1
  const query = getListingQuery()
  const target = { query: { ...query, page: undefined, limit: undefined } }

  if (router.resolve(target).fullPath === route.fullPath) {
    await loadListings(query)
  } else {
    await router.replace(target)
  }
}

function changePage(page: number) {
  if (page < 1 || page > totalPages.value || page === filters.page) return

  void router.push({ query: { ...route.query, page: page === 1 ? undefined : page, limit: undefined } })
}

function retryLoad() {
  readFiltersFromRoute()
  void loadListings(getListingQuery())
}

function selectCategory(id: number | null) {
  filters.categoryId = id
  void applyFilters()
}

function resetFilters() {
  filters.categoryId = null
  filters.search = ''
  filters.minPrice = ''
  filters.maxPrice = ''
  filters.sort = 'newest'
  void applyFilters()
}

watch(
  () => route.query,
  () => {
    readFiltersFromRoute()
    void loadListings(getListingQuery())
  },
  { immediate: true },
)

onMounted(async () => {
  try {
    const response = await http.get<Category[]>('/categories')
    categories.value = response.data
  } catch (e) {
    categoryError.value = getErrorMessage(e)
  }
})

onBeforeUnmount(() => activeRequest?.abort())
</script>

<template>
  <section class="space-y-6">
    <h1 class="text-3xl font-bold">Объявления</h1>

    <CategoryTiles
      :model-value="filters.categoryId"
      :categories="categories"
      @update:model-value="selectCategory"
    />

    <p v-if="categoryError" class="text-error text-sm" role="alert">{{ categoryError }}</p>

    <form class="space-y-3" @submit.prevent="applyFilters">
      <div class="flex items-center gap-2">
        <input
          v-model.trim="filters.search"
          type="search"
          maxlength="150"
          aria-label="Поиск объявлений"
          placeholder="Поиск по объявлениям"
          class="input min-w-0 flex-1"
        />
        <button type="submit" class="btn btn-primary px-5 sm:px-8">Найти</button>
      </div>

      <div class="grid grid-cols-2 gap-2 sm:flex sm:flex-wrap sm:items-center">
        <label class="input input-sm w-full min-w-0 sm:w-44">
          <span class="shrink-0 text-base-content/60">От</span>
          <input
            v-model.number="filters.minPrice"
            type="number"
            min="0"
            max="9999999999.99"
            step="0.01"
            aria-label="Цена от, ₽"
            placeholder="0"
            class="min-w-0"
          />
          <span class="shrink-0 text-base-content/60">₽</span>
        </label>

        <label class="input input-sm w-full min-w-0 sm:w-44">
          <span class="shrink-0 text-base-content/60">До</span>
          <input
            v-model.number="filters.maxPrice"
            type="number"
            min="0"
            max="9999999999.99"
            step="0.01"
            aria-label="Цена до, ₽"
            placeholder="—"
            class="min-w-0"
          />
          <span class="shrink-0 text-base-content/60">₽</span>
        </label>

        <div class="col-span-2 flex items-center gap-2 sm:ml-auto">
          <select
            v-model="filters.sort"
            aria-label="Сортировка"
            class="select select-sm min-w-0 flex-1 sm:w-44 sm:flex-none"
            @change="applyFilters"
          >
            <option v-for="option in sortOptions" :key="option.value" :value="option.value">
              {{ option.label }}
            </option>
          </select>
          <button type="button" class="btn btn-ghost btn-sm shrink-0" @click="resetFilters">Сбросить</button>
        </div>
      </div>

      <p v-if="filterError" class="text-error text-sm" role="alert">{{ filterError }}</p>
    </form>

    <p v-if="loading">Загрузка…</p>
    <div v-else-if="error" class="alert alert-error" role="alert">
      {{ error }}
      <button type="button" class="btn btn-sm" @click="retryLoad">Повторить</button>
    </div>
    <p v-else-if="listings.length === 0">Объявлений по заданным параметрам нет.</p>

    <template v-else>
      <p class="text-sm opacity-70">
        Показано {{ firstResult }}–{{ lastResult }} из {{ total }}
      </p>

      <div class="grid grid-cols-2 gap-3 sm:grid-cols-3 sm:gap-4 lg:grid-cols-4">
        <ListingCard v-for="listing in listings" :key="listing.id" :listing="listing" />
      </div>

      <nav v-if="totalPages > 1" aria-label="Страницы каталога" class="flex flex-wrap items-center justify-center gap-2">
        <button
          type="button"
          class="btn btn-sm"
          :disabled="filters.page === 1"
          @click="changePage(filters.page - 1)"
        >
          Назад
        </button>

        <button
          v-for="page in visiblePages"
          :key="page"
          type="button"
          class="btn btn-sm"
          :class="{ 'btn-primary': page === filters.page }"
          :aria-current="page === filters.page ? 'page' : undefined"
          @click="changePage(page)"
        >
          {{ page }}
        </button>

        <button
          type="button"
          class="btn btn-sm"
          :disabled="filters.page === totalPages"
          @click="changePage(filters.page + 1)"
        >
          Вперёд
        </button>
      </nav>
    </template>
  </section>
</template>
