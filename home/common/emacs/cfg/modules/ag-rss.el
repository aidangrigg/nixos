(add-hook 'elfeed-show-mode-hook #'olivetti-mode)

(setq elfeed-feeds
      '("https://neilzone.co.uk/index.xml"
        "https://evanhahn.com/blog/index.xml"
        "https://geohot.github.io/blog/feed.xml"
        "https://whhone.com/index.xml"
	"https://chriskiehl.com/rss.xml"
	"https://thefloatingcontinent.com/rss.xml"
	"https://tyma.com/feed.xml"
	"https://mariusbancila.ro/blog/sitemap.rss" ;; just links...
	"https://blog.jim-nielsen.com/feed.xml"
	"https://daverupert.com/atom.xml"
	))

(provide 'ag-rss)
