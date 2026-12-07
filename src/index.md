---
layout: default
---

# Welcome to anantone's Corner

<p class="intro">Thoughts about programming and writing, from a learner's perspective. Attempts, self-taught tutorials, pet projects, experiments.</p>
<p class="elsewhere">I'm anantone on <a href="https://github.com/anantone">GitHub</a> and <a href="https://codeberg.org/anantone">Codeberg</a>, also known as <a href="https://antoine.bargel.org">Antoine Bargel</a>.</p>

## Posts

<%= render Shared::PostList.new(posts: collections.posts.resources) %>
