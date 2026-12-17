extends RefCounted
## Text that goes to a person, never route identifiers, save keys or commands.
## The Ledger draws its own letters, so Control's auto-translate cannot help it.
static var _locale:=""
static var _language:=""
static var _tokens:RegEx
static var _fields:RegEx

# Locales without a catalogue keep the English plates byte-for-byte. This also
# keeps changing prices and wave counters out of the StringName pool.
static func language()->String:
	var name:=TranslationServer.get_locale()
	if name!=_locale:
		_locale=name
		_language=""
		for installed:String in TranslationServer.get_loaded_locales():
			if installed.get_slice("_",0)==name.get_slice("_",0):
				_language=name
				break
	return _language

# Only needed when installing or removing a catalogue at runtime while the
# preferred language stays the same.
static func refresh():
	_locale=""

static func local_numbers(text:String,lang:String)->String:
	if lang.is_empty():return text
	# TextServer treats the letter e as an exponent. Never send it prose.
	# Leave physical key names and the stamped L1/R3 ratings untouched.
	if not _tokens:_tokens=RegEx.create_from_string("(?<![A-Za-z0-9])[0-9]+(?:\\.[0-9]+)?(?![A-Za-z0-9])")
	var result:=""
	var pos:=0
	for token in _tokens.search_all(text):
		result+=text.substr(pos,token.get_start()-pos)
		result+=TextServerManager.get_primary_interface().format_number(token.get_string(),lang)
		pos=token.get_end()
	return text if pos==0 else result+text.substr(pos)

static func text(source:String)->String:
	var lang:=language()
	if lang.is_empty() or source.is_empty() or source=="DUSTLINE":return source
	if source.is_valid_int() or source.is_valid_float():
		return TextServerManager.get_primary_interface().format_number(source,lang)
	return local_numbers(String(TranslationServer.translate(source)),lang)

static func caps(source:String)->String:
	return text(source).to_upper()

# Translate the complete sentence while its named fields are still intact.
# Missing or damaged translations should never hide a cost or change a key.
static func fill(source:String,translation:String,fields:Dictionary)->String:
	if translation!=source:
		if not _fields:_fields=RegEx.create_from_string("\\{([^{}]+)\\}")
		for key in fields:
			if not translation.contains("{"+str(key)+"}"):return source.format(fields)
		for item in _fields.search_all(translation):
			if not fields.has(item.get_string(1)):return source.format(fields)
	return translation.format(fields)

static func line(source:String,fields:Dictionary)->String:
	if language().is_empty():return source.format(fields)
	return local_numbers(fill(source,String(TranslationServer.translate(source)),fields),_language)

static func count(one:String,many:String,n:int)->String:
	var source:=one if n==1 else many
	if language().is_empty():return source.format({"count":n})
	var translated:=String(TranslationServer.translate_plural(one,many,n))
	return local_numbers(fill(source,translated,{"count":n}),_language)
