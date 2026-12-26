#include "Request.hpp"

Request::Request() {};

// =========== GETTERS ===========

std::string Request::getMethod() {
	return _method;
}

std::string Request::getLocation() {
	return _location;
}

std::string Request::getVersionHttp() {
	return _versionHttp;
}

std::string Request::getHost() {
	return _host;
}

std::string Request::getUserAgent() {
	return _userAgent;
}

std::string Request::getConnection() {
	return _connection;
}

int	Request::getContentLength() {
	return _contentLength;
}

int Request::getStatusCode() {
	return _statusCode;
}

std::string Request::getContenttype() {
	return _contentType;
}

std::string Request::getBody() {
	return _body;
}

std::string Request::getQueryString() const {
	return _queryString;
}


// ========== SETTERS ===========

void Request::setHost(std::string value) {
	_host = value;
}

void Request::setUserAgent(std::string value) {
	_userAgent = value;
}

void Request::setConnection(std::string value) {
	_connection = value;
}

void Request::setContentLength(std::string value) {
	_contentLength = atoi(value.c_str());
}

void Request::setContentType(std::string value) {
	_contentType = value;
}

void Request::setStatusCode(int value) {
	_statusCode = value;
}

void Request::setQueryString(const std::string& queryString) {
	_queryString = queryString;
}

void Request::setBody(const std::string& body) {
    _body = body;
}


// ========== FUNCTIONS ==========

void Request::setupValues(std::string key, std::string value) {
	if (key == "Host")
		setHost(value);
	else if (key == "User-Agent")
		setUserAgent(value);
	else if (key == "Connection")
		setConnection(value);
	else if (key == "Content-Length")
		setContentLength(value);
	else if (key == "Content-Type")
		setContentType(value);
}


int Request::parseHeader(const std::string& header) {
    std::string line;
    std::istringstream stream(header);
    bool firstLine = true;

    _contentLength = 0;
    _statusCode = 0;

    // Lire l'en-tête HTTP
    while (std::getline(stream, line)) {
        if (line == "\r")
            break;

        if (firstLine) {
            std::stringstream firstLineStream(line);
            firstLineStream >> _method >> _location >> _versionHttp;

            size_t queryPos = _location.find('?');
            if (queryPos != std::string::npos) {
                _queryString = _location.substr(queryPos + 1);
                _location = _location.substr(0, queryPos);
            } else {
                _queryString = "";
            }
            firstLine = false;
        } else {
            size_t colonPos = line.find(':');
            if (colonPos != std::string::npos) {
                std::string key = line.substr(0, colonPos);
                std::string value = line.substr(colonPos + 1);

                size_t start = key.find_first_not_of(" \t");
                size_t end = key.find_last_not_of(" \t");
                if (start == std::string::npos)
                    continue; // no header name: ignore the line
                key = key.substr(start, end - start + 1);

                start = value.find_first_not_of(" \t");
                end = value.find_last_not_of(" \t");
                if (start == std::string::npos)
                    continue;
                value = value.substr(start, end - start + 1);

                setupValues(key, value);
            }
        }
    }
    
    return 0;
}
