#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="webdev-mini-academy"
echo "Creating project in ./${ROOT_DIR} ..."

# Create directories
mkdir -p "${ROOT_DIR}/src/_includes"
mkdir -p "${ROOT_DIR}/src/courses"
mkdir -p "${ROOT_DIR}/src/assets"

# README.md
cat > "${ROOT_DIR}/README.md" <<'README'
# WebDev Mini Academy — Eleventy Starter (Netlify-ready)

A minimal Udemy-like static site to teach web development. Built with Eleventy (11ty). Courses are Markdown files; deploy to Netlify for free.

Features
- Courses as Markdown (easy to add/edit)
- Course listing and individual course pages
- Client-side search and tag filter
- Netlify Forms "Enroll" button (collect emails without a backend)
- Simple responsive CSS, easy to customize

Quick start (local)
1. Install:
   npm install

2. Run dev:
   npm run dev
   - Opens at http://localhost:8080

3. Build (for Netlify):
   npm run build
   - Output: _site

Add a course
- Create a Markdown file in src/courses/, e.g. src/courses/my-course.md
- Add frontmatter: title, slug, description, instructor, price, tags, published: true

Deploy to Netlify
1. Create a new site on Netlify and connect your GitHub repo (or drag-and-drop the built _site).
2. Build command: npm run build
3. Publish directory: _site
4. (Optional) Enable Netlify Forms notifications or connect a webhook to get form submissions.

Netlify Forms
- Enrollment form posts to Netlify. You can view submissions in Netlify dashboard under "Forms".

Customization ideas
- Add videos (host on Vimeo, Cloudflare Stream, Mux or S3).
- Add instructor pages (create more frontmatter fields).
- Add payment integration with Stripe via serverless functions (requires a backend).
- Add authentication via Netlify Identity if you need a login.

If you'd like, I can:
- Walk you through connecting this repo to Netlify and configuring builds.
- Provide a short Netlify Function + Stripe example if you plan to sell courses.
README

# package.json
cat > "${ROOT_DIR}/package.json" <<'PACKAGE'
{
  "name": "webdev-mini-academy",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "eleventy --serve",
    "build": "eleventy",
    "start": "eleventy --serve"
  },
  "dependencies": {},
  "devDependencies": {
    "@11ty/eleventy": "^1.0.0"
  }
}
PACKAGE

# .eleventy.js
cat > "${ROOT_DIR}/.eleventy.js" <<'ELEVENTY'
module.exports = function(eleventyConfig) {
  // Passthrough for static assets
  eleventyConfig.addPassthroughCopy("src/assets");

  // Collections: courses
  eleventyConfig.addCollection("courses", function(collectionApi) {
    // only published courses
    return collectionApi.getFilteredByGlob("src/courses/*.md").filter(item => {
      const published = item.data.published;
      return published === undefined ? true : published;
    }).sort((a, b) => {
      // sort by date desc or by title
      const da = a.date || new Date(0);
      const db = b.date || new Date(0);
      return db - da;
    });
  });

  return {
    dir: {
      input: "src",
      includes: "_includes",
      output: "_site",
      data: "_data"
    },
    markdownTemplateEngine: "njk",
    htmlTemplateEngine: "njk",
    templateFormats: ["html", "md", "njk"]
  };
};
ELEVENTY

# netlify.toml
cat > "${ROOT_DIR}/netlify.toml" <<'NETLIFY'
[build]
  publish = "_site"
  command = "npm run build"

[context.production.environment]
  NODE_VERSION = "18"

[[headers]]
  for = "/*"
  [headers.values]
    X-Frame-Options = "DENY"
    X-Content-Type-Options = "nosniff"
NETLIFY

# .gitignore
cat > "${ROOT_DIR}/.gitignore" <<'GITIGNORE'
node_modules
_site
.env
GITIGNORE

# src/_includes/base.njk
cat > "${ROOT_DIR}/src/_includes/base.njk" <<'BASE'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width,initial-scale=1" />
    <title>{{ title | default("WebDev Mini Academy") }}</title>
    <link rel="stylesheet" href="/assets/styles.css" />
  </head>
  <body>
    <header class="site-header">
      <div class="wrap">
        <a href="/" class="logo">WebDev Mini Academy</a>
        <nav>
          <a href="/">Courses</a>
          <a href="/about/">About</a>
        </nav>
      </div>
    </header>

    <main class="wrap">
      {{ content | safe }}
    </main>

    <footer class="site-footer">
      <div class="wrap">
        <p>Made with ❤️ — teach web development.</p>
      </div>
    </footer>

    <script src="/assets/search.js" defer></script>
  </body>
</html>
BASE

# src/index.njk
cat > "${ROOT_DIR}/src/index.njk" <<'INDEX'
---
title: Home
layout: _includes/base.njk
---

<section class="hero">
  <h1>Learn Web Development</h1>
  <p>Simple courses to help you build real projects.</p>
</section>

<section class="controls">
  <input id="search" placeholder="Search courses..." aria-label="Search courses" />
  <select id="tagFilter">
    <option value="">All tags</option>
    {% set tags = [] %}
    {% for c in collections.courses %}
      {% if c.data.tags %}
        {% for t in c.data.tags %}
          {% if t not in tags %}
            {% set tags = tags.concat([t]) %}
          {% endif %}
        {% endfor %}
      {% endif %}
    {% endfor %}
    {% for t in tags %}
      <option value="{{ t }}">{{ t }}</option>
    {% endfor %}
  </select>
</section>

<section id="courses">
  <ul class="course-list">
  {% for course in collections.courses %}
    <li class="course-item" data-title="{{ course.data.title | lower }}" data-tags="{{ (course.data.tags or []).join(' ') }}">
      <h2><a href="{{ course.url }}">{{ course.data.title }}</a></h2>
      <p class="meta">Instructor: {{ course.data.instructor }} • {{ course.data.price == 0 ? "Free" : "$" ~ course.data.price }}</p>
      <p>{{ course.data.description }}</p>
      <p class="tags">{{ (course.data.tags or []).join(', ') }}</p>
    </li>
  {% endfor %}
  </ul>
</section>
INDEX

# src/_includes/course.njk
cat > "${ROOT_DIR}/src/_includes/course.njk" <<'COURSE'
---
layout: _includes/base.njk
---
<article class="course">
  <h1>{{ title }}</h1>
  <p class="meta">Instructor: {{ instructor }} • {{ price == 0 ? "Free" : ("$" ~ price) }}</p>

  <section class="course-description">
    {{ content | safe }}
  </section>

  {% if lessons %}
  <section>
    <h2>Curriculum</h2>
    <ol>
      {% for lesson in lessons %}
        <li>{{ lesson.title }} {% if lesson.duration %}— {{ lesson.duration }}s{% endif %}</li>
      {% endfor %}
    </ol>
  </section>
  {% endif %}

  <section>
    <form name="enroll" method="POST" data-netlify="true" class="enroll-form">
      <input type="hidden" name="form-name" value="enroll" />
      <input type="hidden" name="course" value="{{ slug }}" />
      <label>
        Your email
        <input type="email" name="email" required placeholder="you@example.com" />
      </label>
      <button type="submit" class="btn">Enroll</button>
      <p class="note">This is a free enrollment form. For paid courses, add a payment flow (serverless function + Stripe).</p>
    </form>
  </section>
</article>
COURSE

# src/about.njk
cat > "${ROOT_DIR}/src/about.njk" <<'ABOUT'
---
title: About
layout: _includes/base.njk
---
<h1>About</h1>
<p>This site is a minimal starter for teaching web development. Courses are stored as Markdown files in <code>src/courses/</code>. Deploy to Netlify for free hosting.</p>
ABOUT

# src/courses/full-stack-nextjs.md
cat > "${ROOT_DIR}/src/courses/full-stack-nextjs.md" <<'COURSEMD'
---
title: Full-Stack Web Development with Next.js
slug: full-stack-nextjs
description: Learn React, Next.js, API routes, deployment, and build real projects.
instructor: Jane Instructor
price: 0
date: 2025-01-01
tags:
  - react
  - nextjs
  - javascript
published: true
layout: _includes/course.njk
lessons:
  - title: Intro & Setup
    duration: 300
  - title: Project Structure
    duration: 420
---
<p>Build a real full-stack app using Next.js, fetch data from APIs, and learn deployment best practices.</p>
COURSEMD

# src/assets/styles.css
cat > "${ROOT_DIR}/src/assets/styles.css" <<'CSS'
:root{
  --bg:#f7f8fb;
  --card:#ffffff;
  --accent:#0b5cff;
  --muted:#6b7280;
  --max:1100px;
}
*{box-sizing:border-box}
body{
  font-family:system-ui,-apple-system,Segoe UI,Roboto,"Helvetica Neue",Arial;
  margin:0;
  background:var(--bg);
  color:#0b0f13;
  line-height:1.5;
}
.wrap{max-width:var(--max);margin:0 auto;padding:1rem}
.site-header{background:var(--card);border-bottom:1px solid #e6e9ee}
.site-header .wrap{display:flex;align-items:center;justify-content:space-between;padding:1rem}
.logo{font-weight:700;color:var(--accent);text-decoration:none}
.site-header nav a{margin-left:1rem;color:var(--muted);text-decoration:none}
.hero{padding:2rem 0}
.hero h1{margin:.2rem 0;font-size:2rem}
.controls{display:flex;gap:.5rem;align-items:center;margin-bottom:1rem}
.controls input, .controls select{padding:.5rem;border:1px solid #e3e6ee;border-radius:6px}
.course-list{list-style:none;padding:0;margin:0;display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:1rem}
.course-item{background:var(--card);padding:1rem;border-radius:8px;border:1px solid #eef1f6}
.course-item h2{margin:.2rem 0}
.course-item .meta{font-size:.9rem;color:var(--muted)}
.tags{font-size:.85rem;color:var(--muted);margin-top:.5rem}
.course{background:var(--card);padding:1rem;border-radius:8px;border:1px solid #eef1f6;margin-bottom:1rem}
.enroll-form{margin-top:1rem;display:flex;flex-direction:column;gap:.5rem;max-width:420px}
.enroll-form input[type="email"]{padding:.5rem;border:1px solid #e3e6ee;border-radius:6px}
.btn{background:var(--accent);color:#fff;border:none;padding:.6rem .9rem;border-radius:6px;cursor:pointer}
.note{font-size:.85rem;color:var(--muted);margin-top:.5rem}
.site-footer{padding:1rem;margin-top:2rem;color:var(--muted)}
@media (max-width:600px){.controls{flex-direction:column;align-items:stretch}}
CSS

# src/assets/search.js
cat > "${ROOT_DIR}/src/assets/search.js" <<'SEARCH'
// Simple client-side search + tag filter
document.addEventListener("DOMContentLoaded", function() {
  const input = document.getElementById("search");
  const tag = document.getElementById("tagFilter");
  const list = document.getElementById("courses");

  if (!input || !list) return;

  function filter() {
    const q = (input.value || "").trim().toLowerCase();
    const t = (tag.value || "").toLowerCase();

    const items = document.querySelectorAll(".course-item");
    items.forEach(item => {
      const title = item.getAttribute("data-title") || "";
      const tags = (item.getAttribute("data-tags") || "").toLowerCase();

      const matchesQuery = q === "" || title.includes(q) || tags.includes(q);
      const matchesTag = t === "" || tags.split(" ").includes(t);

      if (matchesQuery && matchesTag) {
        item.style.display = "";
      } else {
        item.style.display = "none";
      }
    });
  }

  input.addEventListener("input", filter);
  tag.addEventListener("change", filter);
});
SEARCH

# Create the zip
echo "Zipping project..."
cd "${ROOT_DIR}"
zip -r "../${ROOT_DIR}.zip" ./*
cd ..

echo "Done. Created ${ROOT_DIR}.zip in current directory."
echo
echo "Next steps:"
echo "1) Unzip or open webdev-mini-academy.zip, inspect files."
echo "2) To test locally:"
echo "   cd ${ROOT_DIR}"
echo "   npm install"
echo "   npm run dev"
echo "   Open http://localhost:8080"
echo "3) To push to your empty GitHub repo:"
echo "   git init"
echo "   git add ."
echo "   git commit -m \"Initial commit — Eleventy Netlify starter\""
echo "   git branch -M main"
echo "   git remote add origin <YOUR_REPO_URL>"
echo "   git push -u origin main"
echo
echo "If you want, paste the GitHub repo URL here after pushing and I'll verify the repo and guide you to connect it to Netlify."