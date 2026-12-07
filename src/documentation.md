---
layout: page
title: "Documentation"
---

<p class="intro">Writing about documentation, and practising it.</p>

<%= render Shared::PostList.new(posts: collections.posts.resources, category: "docs", show_tags: false) %>
