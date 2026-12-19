<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import type { Category } from '@/types/api'
import { getErrorMessage } from '@/utils/errors'
import http from '@/api/http'
import { flattenCategories } from '@/utils/categories'

const categories = ref<Category[]>([])
const categoryOptions = computed(() => flattenCategories(categories.value))
const name = ref('')
const parentId = ref<number | null>(null)
const imageFile = ref<File | null>(null)
const imagePreview = ref('')
const imageInput = ref<HTMLInputElement | null>(null)
const loading = ref(false)
const creating = ref(false)
const deletingIds = ref<number[]>([])
const error = ref('')

function clearImage() {
  if (imagePreview.value) URL.revokeObjectURL(imagePreview.value)

  imageFile.value = null
  imagePreview.value = ''
  if (imageInput.value) imageInput.value.value = ''
}

function selectImage(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  if (!file) return

  error.value = ''

  if (!['image/jpeg', 'image/png', 'image/webp'].includes(file.type)) {
    error.value = 'Выберите изображение JPEG, PNG или WebP'
    clearImage()
    return
  }

  if (file.size > 5 * 1024 * 1024) {
    error.value = 'Размер изображения не должен превышать 5 МБ'
    clearImage()
    return
  }

  if (imagePreview.value) URL.revokeObjectURL(imagePreview.value)
  imageFile.value = file
  imagePreview.value = URL.createObjectURL(file)
}

async function loadCategories() {
  loading.value = true
  error.value = ''

  try {
    const response = await http.get<Category[]>('/categories')
    categories.value = response.data
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    loading.value = false
  }
}

async function createCategory() {
  if (creating.value) return

  const categoryName = name.value.trim()
  if (!categoryName) {
    error.value = 'Введите название категории'
    return
  }

  creating.value = true
  error.value = ''

  try {
    const data = new FormData()
    data.append('name', categoryName)

    if (parentId.value !== null) data.append('parent_id', String(parentId.value))
    if (imageFile.value) data.append('image', imageFile.value)

    const response = await http.post<Category>('/categories', data)
    categories.value.push(response.data)
    name.value = ''
    clearImage()
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    creating.value = false
  }
}

async function removeCategory(category: Category) {
  if (deletingIds.value.includes(category.id)) return
  if (!window.confirm(`Удалить категорию «${category.name}»?`)) return

  deletingIds.value.push(category.id)
  error.value = ''

  try {
    await http.delete(`/categories/${category.id}`)
    categories.value = categories.value.filter(item => item.id !== category.id)
    if (parentId.value === category.id) parentId.value = null
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    deletingIds.value = deletingIds.value.filter(id => id !== category.id)
  }
}

onMounted(loadCategories)
onBeforeUnmount(clearImage)
</script>

<template>
  <section class="space-y-4 rounded-box bg-base-200 p-4 sm:p-6">
    <h2 class="text-xl font-bold">Управление категориями</h2>

    <form class="grid gap-4 md:grid-cols-2" @submit.prevent="createCategory">
      <label class="min-w-0">
        <span class="mb-1 block text-sm font-medium">Новая категория</span>
        <input
          v-model.trim="name"
          type="text"
          class="input w-full"
          placeholder="Название категории"
          maxlength="50"
          :disabled="creating"
          required
        />
      </label>

      <label class="min-w-0">
        <span class="mb-1 block text-sm font-medium">Родительская категория</span>
        <select v-model="parentId" class="select w-full" :disabled="creating || loading">
          <option :value="null">Без родителя (основная категория)</option>
          <option v-for="category in categoryOptions" :key="category.id" :value="category.id">
            {{ category.path }}
          </option>
        </select>
      </label>

      <div class="space-y-2 md:col-span-2">
        <label for="category-image" class="block text-sm font-medium">Изображение категории</label>

        <div class="flex flex-wrap items-center gap-3">
          <img
            v-if="imagePreview"
            :src="imagePreview"
            alt="Предпросмотр изображения категории"
            class="h-16 w-24 rounded-lg bg-base-100 object-contain"
          />
          <div class="min-w-0 flex-1">
            <input
              id="category-image"
              ref="imageInput"
              type="file"
              accept="image/jpeg,image/png,image/webp"
              class="file-input w-full"
              :disabled="creating"
              @change="selectImage"
            />
            <p class="mt-1 text-xs opacity-70">JPEG, PNG или WebP, до 5 МБ.</p>
          </div>
          <button v-if="imagePreview" type="button" class="btn btn-ghost btn-sm" :disabled="creating" @click="clearImage">
            Убрать фото
          </button>
        </div>
      </div>

      <button type="submit" class="btn btn-primary w-fit md:col-span-2" :disabled="creating || loading">
        {{ creating ? 'Создание…' : 'Добавить категорию' }}
      </button>
    </form>

    <p v-if="error" class="alert alert-error" role="alert">{{ error }}</p>
    <span v-if="loading" class="loading loading-spinner"></span>
    <p v-else-if="!categories.length && !error" class="opacity-60">Категорий пока нет</p>

    <ul v-else-if="categories.length" class="divide-y divide-base-300">
      <li
        v-for="category in categoryOptions"
        :key="category.id"
        class="flex items-center justify-between gap-3 py-3"
        :style="{ paddingLeft: `${Math.min(category.depth, 6) * 16}px` }"
      >
        <div class="flex min-w-0 items-center gap-3">
          <img v-if="category.image_url" :src="category.image_url" alt="" class="size-12 rounded-lg bg-base-100 object-contain" />
          <span class="min-w-0 break-words font-medium" :title="category.path">
            <span v-if="category.depth > 0" class="opacity-60">↳ </span>{{ category.name }}
          </span>
        </div>
        <button
          type="button"
          class="btn btn-error btn-outline btn-sm"
          :disabled="deletingIds.includes(category.id)"
          @click="removeCategory(category)"
        >
          Удалить
        </button>
      </li>
    </ul>
  </section>
</template>
