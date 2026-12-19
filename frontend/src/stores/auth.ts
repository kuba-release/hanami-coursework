import { computed, ref } from 'vue'
import { defineStore } from 'pinia'
import * as authApi from '@/api/auth'
import type { RegisterData, Role, User } from '@/types/api'

const TOKEN_KEY = 'token'

// Хранилище (store) Pinia: данные о пользователе, доступные из любого компонента
export const useAuthStore = defineStore('auth', () => {
  // ----- Состояние (state) -----
  const token = ref<string | null>(localStorage.getItem(TOKEN_KEY))
  const user = ref<User | null>(null)

  // ----- Вычисляемые значения (getters) -----
  const isAuthenticated = computed(() => Boolean(token.value))
  const fullName = computed(() => user.value?.name ?? '')

  function hasRole(...roles: Role[]): boolean {
    return user.value !== null && roles.includes(user.value.role)
  }

  // ----- Действия (actions) -----
  function setToken(value: string | null) {
    token.value = value
    if (value) {
      localStorage.setItem(TOKEN_KEY, value)
    } else {
      localStorage.removeItem(TOKEN_KEY)
    }
  }

  async function fetchProfile() {
    user.value = await authApi.getProfile()
  }

  async function login(email: string, password: string) {
    const data = await authApi.login(email, password)
    setToken(data.access_token)
    await fetchProfile()
  }

  async function register(data: RegisterData) {
    await authApi.register(data)
    await login(data.email, data.password)
  }

  function logout() {
    setToken(null)
    user.value = null
  }

  // Первая загрузка профиля при открытии сайта (если токен сохранён).
  // Promise запоминается, чтобы профиль запрашивался один раз
  let initPromise: Promise<void> | null = null

  function init(): Promise<void> {
    if (!initPromise) {
      initPromise = token.value ? fetchProfile().catch(logout) : Promise.resolve()
    }
    return initPromise
  }

  return {
    token,
    user,
    isAuthenticated,
    fullName,
    hasRole,
    login,
    register,
    logout,
    fetchProfile,
    init,
  }
})