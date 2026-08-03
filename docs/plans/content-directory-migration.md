# Group Related Content into Subject Directories

## Summary

Group essays and project documents by subject under `content/`. Each primary
subject page becomes the `index.md` for its directory, related supporting pages
and assets live beside it, and all published URLs remain stable through the
existing `content_id` and `aliases` routing.

## Implementation Changes

-   Keep the existing landing pages unchanged:
    -   `content/index.md`
    -   `content/essays/index.md`
    -   `content/projects/index.md`
-   Create the following subject-based structure:

    ```text
    content/
    ├── index.md
    ├── essays/
    │   ├── index.md
    │   └── memoir_devsisters/
    │       ├── index.md
    │       └── memoir_devsisters_00.png
    └── projects/
        ├── index.md
        ├── cookiewiki/
        │   └── index.md
        ├── llm_translation/
        │   ├── index.md
        │   ├── stg_1.md
        │   └── stg_2.md
        └── ltv/
            ├── index.md
            ├── modeling_mcmc.md
            └── stg_1.md
    ```

-   Apply these exact file moves:

    ```text
    content/essays/memoir_devsisters.md
      -> content/essays/memoir_devsisters/index.md
    content/essays/memoir_devsisters_00.png
      -> content/essays/memoir_devsisters/memoir_devsisters_00.png

    content/projects/cookiewiki.md
      -> content/projects/cookiewiki/index.md

    content/projects/llm_translation.md
      -> content/projects/llm_translation/index.md
    content/projects/llm_translation_stg_1.md
      -> content/projects/llm_translation/stg_1.md
    content/projects/llm_translation_stg_2.md
      -> content/projects/llm_translation/stg_2.md

    content/projects/ltv.md
      -> content/projects/ltv/index.md
    content/projects/ltv_modeling_mcmc.md
      -> content/projects/ltv/modeling_mcmc.md
    content/projects/ltv_stg_1.md
      -> content/projects/ltv/stg_1.md
    ```

-   Retain the memoir's current relative image reference after moving the image
    beside its page.
-   Preserve every page's front matter exactly, especially `content_id`,
    `aliases`, and `nav_section`.
-   Do not change canonical `/pages/<content_id>/` links or human-readable
    aliases.
-   Update `DEV.md` to document subject-based directories, primary `index.md`
    pages, colocated supporting pages and assets, and unchanged section landing
    pages.

## Public Interfaces

-   No published URL changes.
-   Existing canonical URLs continue to render the original pages.
-   Existing aliases continue to redirect to the same canonical URLs.
-   The memoir image's generated static-asset path changes internally, but its
    rendered page reference must remain valid.

## Test Plan

-   Run `bundle exec jekyll build` and confirm identity, alias, and
    output-collision validation passes.
-   Verify all eight moved pages still exist at their canonical UUID outputs in
    `_site/pages/`.
-   Verify every existing alias redirect is still generated.
-   Inspect the built memoir HTML and confirm its image URL targets the relocated
    image.
-   Confirm the relocated image exists in
    `_site/content/essays/memoir_devsisters/`.
-   Run the repository's Markdown lint checks.
-   Review the Git diff to ensure changes consist only of the listed moves and
    the documentation update; page contents and identity front matter must not
    change.

## Assumptions

-   The migration applies only to pages under `content/`; `resume/` and
    standalone `apps/` are excluded.
-   Existing section landing pages already satisfy the directory/index
    convention and will not move.
-   LTV and LLM translation supporting pages belong to their respective project
    directories; they do not receive individual directories.
