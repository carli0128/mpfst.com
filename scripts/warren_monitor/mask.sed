s/sk-ant-[a-z0-9]+-[A-Za-z0-9_-]{20,}/<KEY-REDACTED>/g
s/token=[^& "]+/token=<redacted>/g
s#rtsp://[^ "]+#<rtsp omitted>#g
s|set/[0-9A-Za-z_-]+/[^ ]*|set/<path omitted>|g
s|/workspace/survey2cad/[^ ]+|/workspace/survey2cad/<path omitted>|g
s|/workspace/assistant/drafting/tickets/[^ ]+|…/<path omitted>|g
s|public/files/survey2cad/[^ ]+|…/<path omitted>|
s|/root/warren-gateway/uploads/[^ ]+|uploads/<file omitted>|g
s/(--gid [0-9]+ --ticket )[^ ]+/\1<path omitted>/
s/(guardian start pid=[0-9]+).*/\1 <config omitted>/
s/(\[field\] widget state built in [0-9]+ ms:).*/\1 <figures omitted>/
s/(TRADING TURN — phase=[a-z]+ slot=[0-9-]+).*/\1/
s/(SSE Chat \[[^]]*\]).*/\1 <chat text omitted>/
s/(\[skills\] matched [^:]*for: ).*/\1<chat text omitted>/
s/(\[apns\] alert push \[[^]]*\]).*/\1 <title omitted>/
s/(\[liveact\] )[A-Z]+:/\1<ticker>:/
s/(\[notify\] \[(critical|warning|info)\] ).*/\1<content omitted>/
s/(NOTIFY \[[a-z_]+\]:).*/\1 <content omitted>/
s/(\[tool\] Executing: [a-z_]+).*/\1 <args omitted>/
s/(\[tool\] Truncating [a-z_]+ result).*/\1 <rest omitted>/
s/(\[consciousness\] Observation recorded: ).*/\1<omitted>/
s/(File uploaded: |Attached image: |Attachment ).*/\1<file omitted>/
s/(\[field\] (png|jpe?g|webp|heic) → JPEG: ).*/\1<file omitted>/
s/(\[field\] [a-z]+ → [A-Za-z]+: ).*/\1<file omitted>/
s/(\[verify\]   \[[a-z]+\] Claimed ).*/\1<claim omitted>/
s/(\[initiative\] proposed: ).*/\1<title omitted>/
s/(Created goal: goal_[0-9a-z_]+ ).*/\1<title omitted>/
s|/root/warren-gateway/memories/[^ ]+|memories/<file omitted>|
s|/root/warren-gateway/skills/[^ ]+|skills/<file omitted>|
s/(2026-12-(09|10)_[a-z]+)[^ ]*/\1/g
s/^(2026-12-(09|10) [0-9:]+ fired )[a-z_]+.*/\1<job omitted>/
s/(diff review cc_async_[0-9]+: [a-z]+ [a-z]+ [0-9]+\/100 \([^)]*\)).*/\1 <summary omitted>/
s/(\[cc_async\] cc_async_[0-9]+ started detached \([^)]*\)).*/\1 <rest omitted>/
s/(--session-id [0-9a-f-]+).*/\1 <rest omitted>/
s/\+1[0-9]{10}/<phone>/g
s/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}/<mailbox>/g
s/(\[gmail\] )[A-Za-z]+( personal token error).*/\1<name>\2 <omitted>/
s/(\[[a-z_]+\].*(NOTIFY|notify|Summary|summary|result|note|insight)[^:]*:).*/\1 <text omitted>/
s/(\[dream\].*(note|insight|memory|wrote|learned|Dream:)[^:]*:).*/\1 <text omitted>/
s/(PERCEPTION WAKE|fired LLM turn|TRIGGER FIRED|TRIGGER EXPIRED|TRIGGER ENTER REJECTED|trigger P[OR]-|exit \[[a-z]+\]|entry \[[a-z]+\]|perception regime|restored fired set for [0-9-]+:|PDT budget|calendar guard:).*/\1 <detail omitted>/
s/(armed restart of [a-z_]+ in [0-9]+s — reason: [0-9:]+ ET)[^|]*/\1 <reason omitted>/
s/https?:\/\/[^ "]+/<url omitted>/g
s/("(summary|title|reason|note|message|prompt|task)": ?").*/\1<omitted>/
/DUPLICATE CHECK|DUPLICATE PREVENTED|NEEDS REVIEW|customer name|Card already exists|Contact Form|matching card/d
s/(\[correction\] Detected correction \[[a-z_]+\]: ).*/\1<text omitted>/
s/(\[referent\] claude_code on [a-z-]+: [a-z]+ \([^)]*\) — ).*/\1<task omitted>/
s/^(\s*cc_async_[0-9]+ cancelled).*/\1 <reason omitted>/
s/((cancelReason|cancel_reason|"error")[ =:]+).*/\1<reason omitted>/
s/(run_revise\.py|run_pass\.py|gia_draft\.py|gia_revise\.py) .*/\1 <args omitted>/
s/ops_(before|after)_[0-9]+\.json/<file omitted>/g
s/\b(GIA|gia) [0-9]{3,5}( \(REV [0-9]+\))?/\1 <job>/g
s/(\[session\] Session processed: ").*/\1<title omitted>"/
s/(\[session\] Session ")[^"]*(" stored.*)/\1<title omitted>\2/
s/\b[0-9]{4} ?\(?REV ?[0-9]+\)?/<job>/g
s/(\[NOISE GATE\] Fired).*provocations:.*/\1: provocations <text omitted>/
s/(\[referent\] [A-Z]+ [a-z_]+ on [a-z0-9-]+ \([^)]*\):) asked .*/\1 asked <task omitted>/
s/(MANAGE [A-Z]+).*/\1 <detail omitted>/
s/(SSE Chat \[)[^]]*$/\1<mailbox>/
s/(\[DeviceAction\] .* for: ).*/\1<text omitted>/
s/(\[outcome\] ).*/\1<text omitted>/
s/(<path omitted>).*/\1 <args omitted>/
s/(tools\/[a-z]+_)[0-9]{3,}(\.py)/\1<n>\2/
s/(\[control\] STT [^"]*NORMALIZED ").*/\1<transcript omitted>"/
s/(\[control\] Transcribe: result len=[0-9]+ text=).*/\1<transcript omitted>/
s/^• [0-9]{3}-[0-9]{3}-[0-9]{4}.*/• <call-qa line omitted>/
s/^(FLAG|Messages|Funnel): .*/\1: <call-qa text omitted>/
s/\b[0-9]{3}-[0-9]{3}-[0-9]{4}\b/<phone omitted>/g
s/^(Issues: ).*/\1<call-qa content omitted>/
s/^(Funnel( today)?: ).*/\1<call-qa content omitted>/
s/(turn via gateway → [^ ]+) \([^)]*\)/\1 (<name omitted>)/
s/(\[referent\] [a-z_]+ on [a-z]+: [a-z]+ \([0-9.]+, [0-9]+ms\) — ).*/\1<text omitted>/
s/(\[agent\] Sub-agent [A-Za-z0-9_]+ starting: ).*/\1<prompt omitted>/
s/(\[voice\] Context push from voice relay: caller=[^,]*, topic=).*/\1<topic omitted>/
s/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/<email omitted>/g
s/^(\s*)(to|cc|bcc|from|subject|recipient|recipients):( ).*/\1\2:\3<omitted>/I
s/(PAYLOAD[: ]).*/\1<payload omitted>/
s/(REQUESTER CHANNEL[: ]).*/\1<omitted>/
s/(\[verify\] BLOCKED [A-Za-z_]+:).*/\1 <detail omitted>/
s/(requires )[A-Z][a-z]+( approval)/\1<name omitted>\2/
s/(\[agent\] Sub-agent [A-Za-z0-9_]+ resuming \(attempt [0-9]+\): ).*/\1<prompt omitted>/
s/(\[jobs\] resuming sub_agent [A-Za-z0-9_]+ \(attempt [0-9\/]+\): ).*/\1<prompt omitted>/
s/(\[drafting\] <mailbox> [a-z_]+ )[0-9]+/\1<id omitted>/
