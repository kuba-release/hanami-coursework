<script setup lang="ts">
import { computed, onMounted, reactive, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { getErrorMessage } from '@/utils/errors'
import http from '@/api/http'
import type { Category, Listing } from '@/types/api'
import { flattenCategories } from '@/utils/categories'
import ListingOwnerActions from '@/components/ListingOwnerActions.vue'


const auth = useAuthStore();
const route = useRoute()
const router = useRouter()
const form = reactive({
    category_id: '' as number | '',
    description: '',
    title: '',
    price: '' as number | '',
    contact_phone: '',
})
const categories = ref<Category[]>([])
const categoryOptions = computed(() => flattenCategories(categories.value))

const error = ref('')
const loading = ref(false)
const createdId = ref<number | null>(null)
const editingListing = ref<Listing | null>(null)
const ownerActionBusy = ref(false)

const listingId = computed(() => Number(route.params.id) || null)
const isEditing = computed(() => listingId.value !== null)

interface EditablePhoto {
  id?: number
  url: string
  file?: File
}

const photos = ref<EditablePhoto[]>([])
const savedPhotoIds = ref<number[]>([])

    
async function loadCategories() {
    try {
        const response = await http.get<Category[]>('/categories');
        categories.value = response.data
    } catch{
        error.value = 'Ошибка при загрузке категорий'
    }
}

async function loadListing(id: number, signal: AbortSignal) {
  try {
    const response = await http.get<Listing | null>(`/listings/${id}`, { signal })
    if (signal.aborted) return
    const listing = response.data

    if (!listing) {
      throw new Error('Объявление не найдено')
    }

    if (listing.author_id !== auth.user?.id) {
      throw new Error('Нет доступа')
    }

    form.title = listing.title
    form.description = listing.description
    form.price = Number(listing.price)
    form.category_id = listing.category_id
    form.contact_phone = listing.contact_phone ?? ''

    photos.value = listing.photos.map(photo => ({
      id: photo.id,
      url: photo.url,
    }))

    savedPhotoIds.value = listing.photos.map(photo => photo.id)
    editingListing.value = listing
  } catch (e) {
    if (!signal.aborted) error.value = getErrorMessage(e)
  }
}
    

function selectPhotos(event: Event) {
  const input = event.target as HTMLInputElement
  const files = Array.from(input.files ?? [])
  if (photos.value.length + files.length > 15) {
    error.value = 'Максимум 15 фотографий'
    input.value = ''
    photos.value = []
    return
  }
  error.value = ''
  
  for (const file of files){
    photos.value.push({
     url: URL.createObjectURL(file),
     file 
    })
  }
  
}

async function createListing() {
  if (createdId.value === null) {
      const response = await http.post('/listings', form)
      createdId.value = response.data.id
  } else {
    await http.patch(`/listings/${createdId.value}`, form)
  }
  if (createdId.value !== null) {
    await uploadPhotos(createdId.value)
  }
}


async function uploadPhotos(id: number) {
  const newPhotos = photos.value.filter(photo => photo.file)

  if (!newPhotos.length){
    return
  }
  
  const data = new FormData()

  for (const photo of newPhotos) {
    if (photo.file) {
      data.append('photos', photo.file)
    }
  }

  const response = await http.post(
    `/listings/${id}/photos`,
    data,
  )

  newPhotos.forEach((photo, index) => {
    const uploaded = response.data.addedPhotos[index]

    URL.revokeObjectURL(photo.url)

    photo.id = uploaded.id
    photo.url = uploaded.url
    delete photo.file

    savedPhotoIds.value.push(uploaded.id)
  })

}

async function updateListing() {
  const id = listingId.value

  if (id === null) return

  for (const photoId of savedPhotoIds.value){
    if (!photos.value.some(photo => photo.id === photoId)){
      await http.delete(`/listings/${id}/photos/${photoId}`)

      savedPhotoIds.value = savedPhotoIds.value.filter(
        savedId => savedId !== photoId,
      )
    }
  }

  await uploadPhotos(id)

  await http.patch(`/listings/${id}`, {
    ...form,
    photoOrder: photos.value.map(photo => photo.id)
  })

}

function removePhoto(index: number) {
  const [photo] = photos.value.splice(index, 1)

  if (photo?.file) {
    URL.revokeObjectURL(photo.url)
  }
}

function movePhoto(index: number, direction: number) {
  const newIndex = index + direction

  if (newIndex < 0 || newIndex >= photos.value.length) return

  const [photo] = photos.value.splice(index, 1)

  if (photo) {
    photos.value.splice(newIndex, 0, photo)
  }
}


async function submit() {
  if (loading.value || ownerActionBusy.value || (isEditing.value && editingListing.value?.id !== listingId.value)) return

  error.value = ''

  const phone = form.contact_phone.trim().replace(/[\s()-]/g, '')
  if (!/^\+?\d{7,15}$/.test(phone)) {
    error.value = 'Введи корректный номер телефона (от 7 до 15 цифр)'
    return
  }

  form.contact_phone = phone
  loading.value = true

  try {
    

    if (isEditing.value){
      await updateListing()
    } else{
      await createListing()
    }

    await router.push('/')
    
    } catch (e) {
      error.value = getErrorMessage(e)
    } finally {
      loading.value = false
    }
    }

async function returnToProfile(id: number) {
  if (id === listingId.value) await router.push('/profile')
}

watch(listingId, (id, _, onCleanup) => {
  const controller = new AbortController()
  onCleanup(() => {
    controller.abort()
    for (const photo of photos.value) {
      if (photo.file) URL.revokeObjectURL(photo.url)
    }
  })

  editingListing.value = null
  ownerActionBusy.value = false
  createdId.value = null
  error.value = ''
  Object.assign(form, { category_id: '', description: '', title: '', price: '', contact_phone: '' })
  photos.value = []
  savedPhotoIds.value = []

  if (id !== null) void loadListing(id, controller.signal)
}, { immediate: true })

onMounted(loadCategories)
</script>

<template>
<h1 class="text-2xl font-bold sm:text-3xl">
  {{ isEditing ? 'Редактирование объявления' : 'Создание объявления' }}
</h1>
    <form class="flex flex-col gap-4" @submit.prevent="submit">
    <fieldset class="fieldset">
        <label class="label" for="title">Название объявления</label>
        <input v-model.trim="form.title" type="text" id="title" class="input w-full sm:w-80" placeholder="Название объявления" required />
    </fieldset>
    <select required v-model="form.category_id" class="select select-neutral w-full sm:w-80">
    <option disabled value="">Выберите категорию</option>
  
    <option 
    v-for="category in categoryOptions"
    :key="category.id"
    :value="category.id">{{ category.path }}</option>
    </select>
    <textarea class="textarea textarea-ghost w-full sm:w-80" placeholder="Описание товара" v-model="form.description" required></textarea>

    <input
      v-model.number="form.price"
      type="number"
      class="input w-full sm:w-80"
      placeholder="Цена"
      min="0"
      step="0.01"
      required
    />

    <fieldset class="fieldset">
      <label class="label" for="contact-phone">Телефон продавца</label>
      <input
        id="contact-phone"
        v-model.trim="form.contact_phone"
        type="tel"
        autocomplete="tel"
        placeholder="+7 (999) 123-45-67"
        class="input w-full"
        maxlength="40"
        required
      />
      <p class="label whitespace-normal">Номер будет доступен покупателям после публикации объявления.</p>
    </fieldset>

    <div class="grid grid-cols-2 gap-3 sm:grid-cols-3">
  <div v-for="(photo, index) in photos" :key="photo.url" class="min-w-0">
    <img
      :src="photo.url"
      class="aspect-square w-full rounded-lg object-cover"
    />

    <span v-if="index === 0" class="badge badge-primary">
      Главное фото
    </span>

    <div class="mt-2 flex flex-wrap gap-1 sm:gap-2">
      <button type="button" class="btn btn-sm btn-square" aria-label="Переместить фото влево"
        @click="movePhoto(index, -1)">
        ←
      </button>

      <button type="button" class="btn btn-sm btn-square" aria-label="Переместить фото вправо"
        @click="movePhoto(index, 1)">
        →
      </button>

      <button type="button" class="btn btn-error btn-sm btn-square" aria-label="Удалить фото"
        @click="removePhoto(index)">
        ✕
      </button>
    </div>
  </div>
</div>
    <input
  type="file"
  class="file-input w-full sm:w-80"
  multiple
  accept="image/jpeg,image/png,image/webp"
  @change="selectPhotos"
/>
<p v-if="error" class="text-error">{{ error }}</p>

  <button
    type="submit"
    class="btn btn-primary"
    :disabled="loading || ownerActionBusy || (isEditing && !editingListing)"
  >
    <!-- {{ loading ? 'Загрузка...' : 'Опубликовать' }} -->
      {{ isEditing ? 'Сохранить изменения' : 'Опубликовать' }}
  </button>
</form>

  <section v-if="isEditing && editingListing" class="mt-8 space-y-3 border-t border-base-300 pt-5">
    <h2 class="text-xl font-semibold">Управление объявлением</h2>
    <ListingOwnerActions
      :key="editingListing.id"
      v-model:busy="ownerActionBusy"
      :listing="editingListing"
      :disabled="loading"
      @status-changed="returnToProfile"
      @deleted="returnToProfile"
    />
  </section>
</template>
