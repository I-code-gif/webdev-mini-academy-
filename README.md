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