<script setup>
import ResponsiveImage from './ResponsiveImage.vue'
import { formatPrice } from '../api'
import { useLazyMount } from '../composables/useLazyMount'

const props = defineProps({
  dish: { type: Object, required: true },
})
defineEmits(['open'])

const { el, visible } = useLazyMount()
const unavailable = Number(props.dish.f_stoplist) >= 0
</script>

<template>
  <button
    ref="el"
    type="button"
    class="card-frame text-left w-full p-0"
    :class="{ stoplist: unavailable }"
    @click="$emit('open', dish)"
  >
    <template v-if="visible">
      <ResponsiveImage :image="dish.f_image" :alt="dish.f_name" />
      <div class="card-overlay">
        <div class="name-gold text-[10px] leading-tight line-clamp-2 px-0.5">{{ dish.f_name }}</div>
        <div class="price text-[11px] mt-0.5">{{ formatPrice(dish.f_price) }}</div>
      </div>
    </template>
  </button>
</template>
