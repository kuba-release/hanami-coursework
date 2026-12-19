<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { getErrorMessage } from '@/utils/errors'

const auth = useAuthStore()
const router = useRouter()
const form = reactive({ name: '', email: '', password: '', confirmPassword: '' })
const loading = ref(false)
const error = ref('')

async function submit() {
  if (loading.value) return
  error.value = ''

  if (form.password !== form.confirmPassword) {
    error.value = 'Пароли не совпадают'
    return
  }

  loading.value = true
  try {
    await auth.register({
      name: form.name,
      email: form.email,
      password: form.password,
    })
    await router.push('/profile')
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="flex justify-center">
    <form
      class="fieldset bg-base-200 border-base-300 rounded-box w-full max-w-sm border p-6"
      @submit.prevent="submit"
    >
      <h1 class="mb-4 text-2xl font-bold">Регистрация</h1>

      <label class="label" for="register-name">Имя</label>
      <input
        id="register-name" v-model.trim="form.name" type="text" autocomplete="name"
        class="input w-full" placeholder="Введите имя" maxlength="100" required
      />

      <label class="label" for="register-email">Email</label>
      <input
        id="register-email" v-model.trim="form.email" type="email" autocomplete="email"
        class="input w-full" placeholder="Введите email" maxlength="254" required
      />

      <label class="label" for="register-password">Пароль</label>
      <input
        id="register-password" v-model="form.password" type="password" autocomplete="new-password"
        class="input w-full" placeholder="Минимум 8 символов" minlength="8" required
      />

      <label class="label" for="confirm-password">Повторите пароль</label>
      <input
        id="confirm-password" v-model="form.confirmPassword" type="password"
        autocomplete="new-password" class="input w-full" placeholder="Повторите пароль" required
      />

      <p v-if="error" class="text-error mt-2" role="alert">{{ error }}</p>

      <button type="submit" class="btn btn-primary mt-4" :disabled="loading">
        {{ loading ? 'Регистрация…' : 'Зарегистрироваться' }}
      </button>

      <p class="mt-3 text-center">
        Уже есть аккаунт?
        <RouterLink to="/login" class="link link-primary">Войти</RouterLink>
      </p>
    </form>
  </div>
</template>
