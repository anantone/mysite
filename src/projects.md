---
layout: page
title: "Pet Projects"
---

<p class="intro">Programs I'm building to learn, and to use.</p>

<%= render Shared::PostList.new(posts: collections.posts.resources, category: "projects", show_tags: false) %>
