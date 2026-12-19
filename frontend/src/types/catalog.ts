import type { ListingSort } from './api'

// Поля формы фильтров каталога.
export interface CatalogFilters {
  categoryId: number | null
  search: string
  minPrice: number | ''
  maxPrice: number | ''
  sort: ListingSort
  page: number
}

export type FilterChanges = Partial<CatalogFilters>
