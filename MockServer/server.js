#!/usr/bin/env node
/**
 * GeoMeNow local mock server.
 *
 * Usage:
 *   node server.js
 *   MOCK_DELAY_MS=700 node server.js
 *
 * Query helpers:
 *   ?scenario=error
 *   ?scenario=empty
 *   ?scenario=success
 *   ?delay=1000
 *
 * Fixture source:
 *   ../GeoARLearning/Resources/Mock
 */
const http = require("http");
const fs = require("fs");
const path = require("path");
const url = require("url");

const PORT = Number(process.env.PORT || 8080);
const DEFAULT_DELAY = Number(process.env.MOCK_DELAY_MS || 250);
const FIXTURE_DIR = path.resolve(__dirname, "../GeoARLearning/Resources/Mock");

const routes = [
  {
    "method": "DELETE",
    "path": "/me/saved-properties/{propertyId}",
    "fixture": "me/saved-properties.delete.success"
  },
  {
    "method": "DELETE",
    "path": "/searches/saved/{searchId}",
    "fixture": "searches/saved.delete.success"
  },
  {
    "method": "GET",
    "path": "/agents/a_james_hartwell",
    "fixture": "agents/get.success"
  },
  {
    "method": "GET",
    "path": "/ai/geochat/sessions/{id}/messages",
    "fixture": "ai/geochat.messages.get.success"
  },
  {
    "method": "GET",
    "path": "/ai/geochat/summary",
    "fixture": "ai/geochat.summary.success"
  },
  {
    "method": "GET",
    "path": "/ar/properties",
    "fixture": "ar/properties.empty"
  },
  {
    "method": "GET",
    "path": "/ar/properties/p_marina_tower/eligibility",
    "fixture": "ar/eligibility.success.out_of_range"
  },
  {
    "method": "GET",
    "path": "/ar/properties/{id}/eligibility",
    "fixture": "ar/eligibility.success.in_range"
  },
  {
    "method": "GET",
    "path": "/ar/readiness",
    "fixture": "ar/readiness.success"
  },
  {
    "method": "GET",
    "path": "/content/faqs",
    "fixture": "content/faqs.success"
  },
  {
    "method": "GET",
    "path": "/content/legal/privacy",
    "fixture": "content/legal.privacy.success"
  },
  {
    "method": "GET",
    "path": "/content/legal/terms",
    "fixture": "content/legal.terms.success"
  },
  {
    "method": "GET",
    "path": "/content/onboarding",
    "fixture": "content/onboarding.success"
  },
  {
    "method": "GET",
    "path": "/conversations",
    "fixture": "conversations/list.success.page1"
  },
  {
    "method": "GET",
    "path": "/conversations/c_lumina",
    "fixture": "conversations/get.success"
  },
  {
    "method": "GET",
    "path": "/conversations/c_lumina/messages",
    "fixture": "conversations/messages.success.page1"
  },
  {
    "method": "GET",
    "path": "/conversations/c_lumina/messages?cursor=msg_p2",
    "fixture": "conversations/messages.success.page2"
  },
  {
    "method": "GET",
    "path": "/conversations/{id}/messages",
    "fixture": "conversations/messages.empty"
  },
  {
    "method": "GET",
    "path": "/conversations?cursor=conv_p2",
    "fixture": "conversations/list.success.page2"
  },
  {
    "method": "GET",
    "path": "/home/feed",
    "fixture": "home/feed.success"
  },
  {
    "method": "GET",
    "path": "/me",
    "fixture": "me/get.success"
  },
  {
    "method": "GET",
    "path": "/me/ar-history",
    "fixture": "me/ar-history.success.page1"
  },
  {
    "method": "GET",
    "path": "/me/ar-history?cursor=arhist_p2",
    "fixture": "me/ar-history.success.page2"
  },
  {
    "method": "GET",
    "path": "/me/history",
    "fixture": "me/history.success.page1"
  },
  {
    "method": "GET",
    "path": "/me/history?cursor=hist_cursor_page2",
    "fixture": "me/history.success.page2"
  },
  {
    "method": "GET",
    "path": "/me/preferences",
    "fixture": "me/preferences.empty"
  },
  {
    "method": "GET",
    "path": "/me/saved-properties",
    "fixture": "me/saved-properties.success.page1"
  },
  {
    "method": "GET",
    "path": "/me/saved-properties?cursor=saved_p2",
    "fixture": "me/saved-properties.success.page2"
  },
  {
    "method": "GET",
    "path": "/notifications",
    "fixture": "notifications/list.success.page1"
  },
  {
    "method": "GET",
    "path": "/notifications?cursor=notif_p2",
    "fixture": "notifications/list.success.page2"
  },
  {
    "method": "GET",
    "path": "/properties/match-count",
    "fixture": "properties/match-count.empty"
  },
  {
    "method": "GET",
    "path": "/properties/nearby",
    "fixture": "properties/nearby.empty"
  },
  {
    "method": "GET",
    "path": "/properties/p_marina_tower/viewing-availability",
    "fixture": "properties/viewing-availability.success"
  },
  {
    "method": "GET",
    "path": "/properties/p_riverside_apartment",
    "fixture": "properties/detail.success"
  },
  {
    "method": "GET",
    "path": "/properties/p_riverside_apartment/preview",
    "fixture": "properties/preview.success"
  },
  {
    "method": "GET",
    "path": "/properties/search",
    "fixture": "properties/search.empty"
  },
  {
    "method": "GET",
    "path": "/properties/search?q=Giza",
    "fixture": "properties/search.success.page1"
  },
  {
    "method": "GET",
    "path": "/properties/search?q=Giza&cursor=search_p2",
    "fixture": "properties/search.success.page2"
  },
  {
    "method": "GET",
    "path": "/properties/{id}/nearby-pois",
    "fixture": "properties/nearby-pois.empty"
  },
  {
    "method": "GET",
    "path": "/properties/{id}/related",
    "fixture": "properties/related.empty"
  },
  {
    "method": "GET",
    "path": "/properties/{id}/related?cursor=rel_p2",
    "fixture": "properties/related.success.page2"
  },
  {
    "method": "GET",
    "path": "/properties/{id}/viewing-availability",
    "fixture": "properties/viewing-availability.empty"
  },
  {
    "method": "GET",
    "path": "/routing/estimate",
    "fixture": "routing/estimate.success"
  },
  {
    "method": "GET",
    "path": "/searches/recent",
    "fixture": "searches/recent.success"
  },
  {
    "method": "GET",
    "path": "/searches/saved",
    "fixture": "searches/saved.empty"
  },
  {
    "method": "GET",
    "path": "/viewings/upcoming",
    "fixture": "viewings/upcoming.empty"
  },
  {
    "method": "GET",
    "path": "/viewings/v_marina_001",
    "fixture": "viewings/get.success"
  },
  {
    "method": "PATCH",
    "path": "/me",
    "fixture": "me/patch.success"
  },
  {
    "method": "POST",
    "path": "/ai/geochat/sessions",
    "fixture": "ai/geochat.sessions.success"
  },
  {
    "method": "POST",
    "path": "/ai/geochat/sessions/{id}/actions",
    "fixture": "ai/geochat.actions.success"
  },
  {
    "method": "POST",
    "path": "/ai/geochat/sessions/{id}/messages",
    "fixture": "ai/geochat.messages.post.success"
  },
  {
    "method": "POST",
    "path": "/ai/suggestions/viewing-notes",
    "fixture": "ai/suggestions.viewing-notes.success"
  },
  {
    "method": "POST",
    "path": "/ar/sessions",
    "fixture": "ar/sessions.success"
  },
  {
    "method": "POST",
    "path": "/ar/vps/scans",
    "fixture": "ar/vps.scans.success.complete"
  },
  {
    "method": "POST",
    "path": "/auth/login",
    "fixture": "auth/login.success"
  },
  {
    "method": "POST",
    "path": "/auth/logout",
    "fixture": "auth/logout.success"
  },
  {
    "method": "POST",
    "path": "/auth/oauth/apple",
    "fixture": "auth/oauth.apple.success"
  },
  {
    "method": "POST",
    "path": "/auth/oauth/google",
    "fixture": "auth/oauth.google.success"
  },
  {
    "method": "POST",
    "path": "/auth/password/forgot",
    "fixture": "auth/password.forgot.success"
  },
  {
    "method": "POST",
    "path": "/auth/password/reset",
    "fixture": "auth/password.reset.success"
  },
  {
    "method": "POST",
    "path": "/auth/register",
    "fixture": "auth/register.success"
  },
  {
    "method": "POST",
    "path": "/auth/token/refresh",
    "fixture": "auth/token.refresh.success"
  },
  {
    "method": "POST",
    "path": "/conversations",
    "fixture": "conversations/create.success"
  },
  {
    "method": "POST",
    "path": "/conversations/{id}/attachments",
    "fixture": "conversations/attachments.success"
  },
  {
    "method": "POST",
    "path": "/conversations/{id}/messages",
    "fixture": "conversations/messages.post.success"
  },
  {
    "method": "POST",
    "path": "/conversations/{id}/read",
    "fixture": "conversations/read.success"
  },
  {
    "method": "POST",
    "path": "/devices/permissions",
    "fixture": "devices/permissions.success"
  },
  {
    "method": "POST",
    "path": "/me/avatar",
    "fixture": "me/avatar.success"
  },
  {
    "method": "POST",
    "path": "/me/history",
    "fixture": "me/history.post.success"
  },
  {
    "method": "POST",
    "path": "/properties/{id}/share-link",
    "fixture": "properties/share-link.success"
  },
  {
    "method": "POST",
    "path": "/routing/directions",
    "fixture": "routing/directions.success"
  },
  {
    "method": "POST",
    "path": "/searches/saved",
    "fixture": "searches/saved.post.success"
  },
  {
    "method": "POST",
    "path": "/support/tickets",
    "fixture": "support/tickets.success"
  },
  {
    "method": "POST",
    "path": "/viewings",
    "fixture": "viewings/create.success"
  },
  {
    "method": "POST",
    "path": "/viewings/{id}/cancel",
    "fixture": "viewings/cancel.success"
  },
  {
    "method": "POST",
    "path": "/viewings/{id}/reschedule",
    "fixture": "viewings/reschedule.success"
  },
  {
    "method": "PUT",
    "path": "/me/preferences",
    "fixture": "me/preferences.put.success"
  },
  {
    "method": "PUT",
    "path": "/me/saved-properties/{propertyId}",
    "fixture": "me/saved-properties.put.success"
  }
];

function normalize(p) {
  return p.replace(/\/+$/, "") || "/";
}

function routeMatches(pattern, actual) {
  const a = normalize(actual).split("/").filter(Boolean);
  const p = normalize(pattern).split("/").filter(Boolean);
  if (a.length !== p.length) return false;
  return p.every((segment, i) => segment.startsWith("{") && segment.endsWith("}") || segment === a[i]);
}

function findRoute(method, pathname, query) {
  // Prefer exact paths and routes with explicit query parameters before templated routes.
  const candidates = routes.filter(r => r.method === method);
  return candidates
    .sort((a, b) => {
      const aTemplate = a.path.includes("{") ? 1 : 0;
      const bTemplate = b.path.includes("{") ? 1 : 0;
      const aQueryCount = (a.path.match(/=/g) || []).length;
      const bQueryCount = (b.path.match(/=/g) || []).length;
      return (aTemplate - bTemplate) || (bQueryCount - aQueryCount);
    })
    .find(r => {
      const [routePath, routeQueryString] = r.path.split("?");
      if (!routeMatches(routePath, pathname)) return false;
      if (!routeQueryString) return true;
      const required = new URLSearchParams(routeQueryString);
      for (const [key, value] of required.entries()) {
        if (String(query[key] ?? "") !== value) return false;
      }
      return true;
    });
}

function fixturePath(name) {
  return path.join(FIXTURE_DIR, name.replaceAll("/", "__") + ".json");
}

function findScenarioFixture(base, scenario) {
  if (scenario === "success" || scenario === "normal") return base;
  const candidates = [
    base + "." + scenario,
    base.replace(/\.success(?:\.page\d+)?$/, "") + "." + scenario,
    base.replace(/\.success\.page\d+$/, "") + "." + scenario,
    base.replace(/\.empty$/, "") + "." + scenario
  ];
  return candidates.find(candidate => fs.existsSync(fixturePath(candidate))) || base;
}

function statusForFixture(fixture) {
  if (fixture.includes(".error")) return 400;
  if (fixture.includes(".not_found")) return 404;
  if (fixture.includes(".unauthorized")) return 401;
  if (fixture.includes(".empty")) return 200;
  if (fixture.includes("devices/permissions.success")) return 204;
  return 200;
}

function send(res, status, body) {
  res.statusCode = status;
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");
  res.setHeader("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS");
  if (status === 204) { res.end(); return; }
  const payload = body === undefined ? null : body;
  res.end(JSON.stringify(payload));
}

const server = http.createServer((req, res) => {
  if (req.method === "OPTIONS") { send(res, 204); return; }

  const parsed = url.parse(req.url, true);
  const pathname = normalize(parsed.pathname || "/");
  const route = findRoute(req.method, pathname, parsed.query);

  if (!route) {
    send(res, 404, { error: { code: "not_found", message: "Mock endpoint not found" } });
    return;
  }

  const scenario = String(parsed.query.scenario || "success");
  const fixture = findScenarioFixture(route.fixture, scenario);
  const file = fixturePath(fixture);

  if (!fs.existsSync(file)) {
    send(res, 500, { error: { code: "fixture_missing", message: fixture } });
    return;
  }

  const delay = Number(parsed.query.delay || DEFAULT_DELAY);
  setTimeout(() => {
    try {
      const raw = fs.readFileSync(file, "utf8");
      const body = raw.trim() ? JSON.parse(raw) : null;
      send(res, statusForFixture(fixture), body);
    } catch (e) {
      send(res, 500, { error: { code: "invalid_fixture", message: e.message } });
    }
  }, Math.max(0, delay));
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`GeoMeNow Mock API listening on http://localhost:${PORT}`);
  console.log(`Fixtures: ${FIXTURE_DIR}`);
});
