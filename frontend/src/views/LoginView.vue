<script setup lang="ts">
import { reactive, ref } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { getErrorMessage } from '@/utils/errors'
import { getRedirectPath } from '@/utils/redirect'
    const form = reactive({email: '', password: ''})
    const auth = useAuthStore();
    const route = useRoute()
    const router = useRouter()
    
    const loading = ref(false)
    const error = ref('')
async function submit() {

    loading.value = true
    error.value = ''
    try {
      await auth.login(form.email, form.password)
      // Возврат на страницу, с которой пользователя отправили на вход
      router.push(getRedirectPath(route))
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
      <h1 class="mb-4 text-2xl font-bold">Вход</h1>

      <label class="label" for="login-email">Email</label>
      <input
        id="login-email" v-model.trim="form.email" type="email" autocomplete="username"
        class="input w-full" placeholder="Введите email" required
      />

      <label class="label" for="login-password">Пароль</label>
      <input
        id="login-password" v-model="form.password" type="password" autocomplete="current-password"
        class="input w-full" placeholder="Введите пароль" required
      />

      <p v-if="error" class="text-error mt-2" role="alert">{{ error }}</p>

      <button class="btn btn-primary mt-4" type="submit" :disabled="loading">
        {{ loading ? 'Вход…' : 'Войти' }}
      </button>

      <p class="mt-3 text-center">
        Нет аккаунта?
        <RouterLink to="/register" class="link link-primary">Зарегистрироваться</RouterLink>
      </p>
    </form>
  </div>
</template>
