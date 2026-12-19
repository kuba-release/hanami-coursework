export interface Category {
    id:number,
    name:string,
    parent_id: number | null,
    image_url: string | null
}

export interface ListingPhoto {
  id: number
  listing_id: number
  url: string
  position: number
}

export interface Listing {
  id: number
  title: string
  price: string
  contact_phone?: string | null
  description: string
  category_id: number
  author_id: number
  status: 'pending' | 'active' | 'closed'
  rejection_reason?: string | null
  created_at: string
  photos: ListingPhoto[]
  category?: Category
  author?: {
    id: number
    name: string
  }
}
export interface ListingPage {
  items: Listing[]
  total: number
  page: number
  limit: number
  pages: number
}

export type ListingSort = 'newest' | 'oldest' | 'price_asc' | 'price_desc' | 'name_asc' | 'name_desc'

// Параметры GET /listings (QueryListingDto на сервере)
export interface ListingQuery {
  categoryId?: number
  search?: string
  minPrice?: number
  maxPrice?: number
  sort?: ListingSort
  page?: number
  limit?: number
}

// Тело ответа NestJS с ошибкой
export interface ApiError {
  statusCode: number
  message: string | string[]
  error?: string
}


// ===== Пользователи и аутентификация (задание 4) =====

// Роли пользователей (значения совпадают с ENUM в базе данных)
export type Role = 'user' | 'moderator'

export interface User {
  id: number
  email: string
  role: Role
  name: string
}

// Ответ POST /auth/login
export interface LoginResponse {
  access_token: string
}

// Тело POST /auth/register (RegisterDto на сервере)
export interface RegisterData {
  email: string
  password: string
  name: string
}
