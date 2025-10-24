module.exports = function(eleventyConfig) {
  // Passthrough for static assets
  eleventyConfig.addPassthroughCopy("src/assets");

  // Collections: courses
  eleventyConfig.addCollection("courses", function(collectionApi) {
    // only published courses
    return collectionApi
      .getFilteredByGlob("src/courses/*.md")
      .filter(item => {
        const published = item.data.published;
        return published === undefined ? true : published;
      })
      .sort((a, b) => {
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