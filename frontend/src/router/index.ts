import RegisterView from '@/views/RegisterView.vue'
import ProfileView from '@/views/ProfileView.vue'
import { createRouter, createWebHistory } from 'vue-router'
import CatalogView from '@/views/CatalogView.vue'
import LoginView from '@/views/LoginView.vue'
import { useAuthStore } from '@/stores/auth'
import ListingView from '@/views/ListingView.vue'
import CreateListingView from '@/views/CreateListingView.vue'
import ModerationView from '@/views/ModerationView.vue'
import FavoritesView from '@/views/FavoritesView.vue'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    { path: '/register', name: 'register', component: RegisterView, meta: { guestOnly: true } },
    { path: '/profile', name: 'profile', component: ProfileView, meta: { requiresAuth: true } },
    {path: '/', component: CatalogView, meta: {guestOnly:false}},
    {path: '/login', component: LoginView, meta: {guestOnly:true}},
    { path: '/listing/new', redirect: '/listings/new' },
    { path: '/listing/:id([0-9]+)', name: 'listing', component: ListingView },
    { path: '/listings/new', component: CreateListingView, meta: { requiresAuth: true } },
    { path: '/listings/:id/edit', name: 'listing-edit', component:CreateListingView, meta: { requiresAuth: true },},
    { path: '/favorites', name: 'favorites', component: FavoritesView, meta: { requiresAuth: true } },
    { path:'/moderation', component:ModerationView, meta: {requiresAuth: true, requiresModerator: true,}}

  ],
})

router.beforeEach(async (to) => {
  const auth = useAuthStore()

  await auth.init()

  if (to.meta.guestOnly && auth.isAuthenticated) {
    return '/'
  }

  if (to.meta.requiresAuth && !auth.isAuthenticated) {
    return '/login'
  }

  if (to.meta.requiresModerator && !auth.hasRole('moderator')) {
    return '/'
  }
})


export default router
