#!/usr/bin/env node

// Required parameters:
// @raycast.schemaVersion 1
// @raycast.title Add Youtube Video
// @raycast.mode silent

// Optional parameters:
// @raycast.icon youtube.svg 
// @raycast.key ctrl+cmd+y
// @raycast.description Add a Video to Youtube DB Page

// Documentation:
// @raycast.author hs094
// @raycast.authorURL https://raycast.com/hs094


import { execSync } from "node:child_process"
import { Client } from "@notionhq/client"

process.loadEnvFile(`${import.meta.dirname}/.env`)

function getSearchBrowserUrl() {
  const script = `
    const p = Application("System Events").processes.byName("Search");
    const w = p.windows[0];
    if (!w) throw new Error("No Search browser window");
    const group = w.uiElements()[0];
    const url = group.uiElements()
      .map(e => e.value() || e.name())
      .find(v => typeof v === "string" && (v.indexOf("http://") === 0 || v.indexOf("https://") === 0));
    if (!url) throw new Error("Could not find Search address bar URL");
    url;
  `

  try {
    return execSync("osascript -l JavaScript", {
      input: script,
      encoding: "utf-8",
      timeout: 5000,
      stdio: ["pipe", "pipe", "ignore"],
    }).trim()
  } catch {
    throw new Error("Could not get URL from Search")
  }
}

function getBrowserUrl() {
  const browser = execSync(
    `osascript -e ${JSON.stringify('tell application "System Events" to get name of first application process whose frontmost is true')}`,
    {
      encoding: "utf-8",
      timeout: 2000,
      stdio: ["pipe", "pipe", "ignore"],
    }
  ).trim()

  if (browser === "Search") {
    return getSearchBrowserUrl()
  }

  const browsers = {
    Safari: { app: "Safari", tab: "current" },
    "Google Chrome": { app: "Google Chrome", tab: "active" },
    Chromium: { app: "Chromium", tab: "active" },
    "Brave Browser": { app: "Brave Browser", tab: "active" },
    "Microsoft Edge": { app: "Microsoft Edge", tab: "active" },
    Arc: { app: "Arc", tab: "active" },
    Firefox: { app: "Firefox", tab: "active" },
  }
  const selected = browsers[browser]
  if (!selected) {
    throw new Error(`Frontmost app is not a supported browser: ${browser}`)
  }

  try {
    return execSync(
      `osascript -e ${JSON.stringify(`tell application "${selected.app}" to get URL of ${selected.tab} tab of front window`)}`,
      {
        encoding: "utf-8",
        timeout: 2000,
        stdio: ["pipe", "pipe", "ignore"],
      }
    ).trim()
  } catch {
    throw new Error(`Could not get URL from ${browser}`)
  }
}

// Validate that the argument is a YouTube video link and return a canonical
// https://www.youtube.com/watch?v=ID URL, preserving playlist params (list,
// index) and an optional timestamp.
function normalizeYoutubeUrl(input) {
  let url
  try {
    url = new URL(input.trim())
  } catch {
    throw new Error(`Not a valid URL: ${input}`)
  }

  const host = url.hostname.replace(/^www\./, "")
  let videoId

  if (host === "youtu.be") {
    videoId = url.pathname.slice(1)
  } else if (["youtube.com", "m.youtube.com", "music.youtube.com"].includes(host)) {
    if (url.pathname === "/watch") {
      videoId = url.searchParams.get("v")
    } else {
      const m = url.pathname.match(/^\/(?:shorts|embed|live|v)\/([^/]+)/)
      videoId = m?.[1]
    }
  } else {
    throw new Error(`Not a YouTube link: ${input}`)
  }

  if (!videoId || !/^[A-Za-z0-9_-]{11}$/.test(videoId)) {
    throw new Error(`Could not find a YouTube video ID in: ${input}`)
  }

  const clean = new URL("https://www.youtube.com/watch")
  clean.searchParams.set("v", videoId)
  for (const key of ["list", "index", "t"]) {
    const value = url.searchParams.get(key)
    if (value) clean.searchParams.set(key, value)
  }
  return clean.toString()
}

const rawUrl = process.argv[2]?.trim() || getBrowserUrl()

let videoUrl
try {
  videoUrl = normalizeYoutubeUrl(rawUrl)
} catch (err) {
  console.error(err.message)
  process.exit(1)
}

const notion = new Client({ auth: process.env.NOTION_API_KEY })
const response = await notion.pages.create({
  parent: {
    data_source_id: "21f11c95-6c7b-4d66-9450-66561b1f072c"
  },
  properties: {
    Link: {
      url: videoUrl
    }
  }
})
console.log("Added Youtube URL")
