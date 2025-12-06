<template>
  <div id="spa-root">
    <router-view />
  </div>
</template>

<script>
export default {
  name: 'SpaApp'
}
</script>

<style>
#spa-root {
  min-height: 100vh;
}
</style>