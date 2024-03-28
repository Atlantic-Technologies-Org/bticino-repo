@isTest
global class VFC_DilazionePagamentoWSMock implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {

        String xmlString = '<?xml version="1.0" encoding="UTF-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"' +
                'xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">' +
                '<soap:Body>' +
                '<getDilazioniPagamentoResponse xmlns="http://wsecoge.bticino.it/">' +
                '<getDilazioniPagamentoResult>' +
                '<StatoReq>0</StatoReq>' +
                '<cliente>2144</cliente>' +
                '<condizione_pagamento>509</condizione_pagamento>' +
                '<fido>11000490.00</fido>' +
                '<esposizione_attuale>6007315.40</esposizione_attuale>' +
                '<scaduto_30>0</scaduto_30>' +
                '<scaduto_60>0</scaduto_60>' +
                '<scaduto_90>0</scaduto_90>' +
                '<scaduto_oltre>0</scaduto_oltre>' +
                '<ascadere_30>0</ascadere_30>' +
                '<ascadere_60>0</ascadere_60>' +
                '<ascadere_90>0</ascadere_90>' +
                '<ascadere_oltre>6007315.40</ascadere_oltre>' +
                '<esposizione_massima>11000490.00</esposizione_massima>' +
                '<fatturato_ciclico>43965787.79</fatturato_ciclico>' +
                '<fatturato_mese>6007315.40</fatturato_mese>' +
                '</getDilazioniPagamentoResult>' +
                '</getDilazioniPagamentoResponse>' +
                '</soap:Body></soap:Envelope>';

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/xml');
        res.setBody(xmlString);
        res.setStatusCode(200);
        return res;
    }
}