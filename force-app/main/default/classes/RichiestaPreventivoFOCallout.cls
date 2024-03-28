/**
 * Created by dgagliardi on 30/10/2020.
 */

public class RichiestaPreventivoFOCallout {

    public class wrapperCred{
        private String endPoint = null;
        private String token;
        private String redirectUrl;
        private Id oppId;
        private User userObj;
        private Map<String, String> DefaultHeader = new Map<String, String>();
    }

    public class wrapperOutput{
        @AuraEnabled
        public String url;
        @AuraEnabled
        public String errMess;
        @AuraEnabled
        public String errCode;
    }

    @AuraEnabled
    public static wrapperOutput richiestaPreventivazione(Id oppoId){

        String oppId = oppoId;
        User userObj = getUser();

        wrapperOutput wrOutput = new wrapperOutput();

        wrapperCred wrCre = new wrapperCred();
        wrCre.userObj = userObj;
        wrCre.oppId = oppId;

        /** Credenziali api **/
        setCredentials(wrCre);

        /** Popolo l'header della richiesta con i vari token **/
        setHeader(wrCre);

        System.debug('richiestaPreventivazione::DefaultHeader: ' + wrCre);

        /** Eseguo la callout **/
        String bodyStr = setBody(wrCre);
        HttpResponse response = doCallout('POST', wrCre.endPoint, bodyStr, wrCre.DefaultHeader);
        System.debug('richiestaPreventivazione::response: ' + response);
        System.debug('richiestaPreventivazione::response.getStatusCode(): ' + response.getStatusCode());
        System.debug('richiestaPreventivazione::response.getStatusCode(): ' + response.getStatusCode());
        System.debug('richiestaPreventivazione::response.getBody(): ' + response.getBody());
        System.debug('richiestaPreventivazione::response.getStatusCode(): ' + response.getStatusCode());

        /** Gestisco la risposta **/
        if(response.getStatusCode() == 200){
            String urlResp = manageResponse(response.getBody());
            System.debug('richiestaPreventivazione::urlResp: ' + urlResp);
            if(urlResp != null){
                wrOutput.url = urlResp;
            }else{
                wrOutput.errMess = 'No link found';
            }
        }else{
            wrOutput.errMess = response.getBody();
            wrOutput.errCode = String.valueOf(response.getStatusCode());
            //cosa facciamo?

        }/****/
        System.debug('wrOutput: ' + wrOutput);
        return wrOutput;
    }
    
    public static String manageResponse(String jsonBody){

        Map<String, String> values = (Map<String, String>) JSON.deserialize(jsonBody, Map<String, String>.class);
		system.debug('accessurl' + values.get('access-url'));
        if(values != null && !values.isEmpty()){
            if(values.get('access-url') != null){
                return values.get('access-url');
            }
        }
        return null;
    }

    public static wrapperCred setCredentials(wrapperCred wrCre){

        myBticinoCredential__mdt cred = [
                SELECT Id, Token__c, Endpoint__c, RedirectUrl__c
                FROM myBticinoCredential__mdt
                WHERE DeveloperName = 'Default'];

        wrCre.endPoint = cred.Endpoint__c;
        wrCre.token = cred.Token__c;
        wrCre.redirectUrl = cred.RedirectUrl__c;

        return wrCre;
    }

    /**
    auth_token	String	SHA-256 (tokenfisso + salt + codice FTC + data in formato AAAAMMGG) --> il token fisso lo salviamo in qualche custom setting
	ftc_code	String	codice FTC --> campo dello user Z_Cod_FTC_RM__c.
	salt 		String	random string 32 characters
	**/
    public static wrapperCred setHeader(wrapperCred wrCre){

        String randomToken = generateRandomToken(32);

        String today = String.valueOf(System.today()).remove('-');

        String ftcCode = wrCre.userObj.Z_Cod_FTC_RM__c != null ? wrCre.userObj.Z_Cod_FTC_RM__c : '9999999';

        String tokenTot = wrCre.token + randomToken + ftcCode + today;
        System.debug('setHeader::tokenTot:' + tokenTot);
        System.debug('setHeader::wrCre.token:' + wrCre.token);

        Blob hmacSHA256t = Crypto.generateDigest('SHA-256', Blob.valueOf(tokenTot));
        String authIdt =EncodingUtil.convertToHex(hmacSHA256t);

        System.debug('setHeader::hmacSHA256t:' + hmacSHA256t);
        System.debug('setHeader::authIdt:' + authIdt);

        Map<String, String> DefaultHeader = new Map<String, String>();
        DefaultHeader.put('auth_token', authIdt);
        DefaultHeader.put('ftc_code', ftcCode);
        DefaultHeader.put('salt', randomToken);
        DefaultHeader.put('Content-Type', 'application/json');
        DefaultHeader.put('redirect', wrCre.redirectUrl);
        //DefaultHeader.put('bypass', 'andrea.guido@bticino.it');

        wrCre.DefaultHeader = DefaultHeader;

        return wrCre;

    }

    /**
        IdOpportunita: opportunità corrente
        ContactId: Id del contatto che ha stessa email dell'utente corrente e cliente Bticino. Esiste un modo più semplice per recuperare il contatto?
        AccountId: Id dell'account del contatto trovato
        Nome: Nome del contatto
        Cognome: Cognome del contatto
        Email: email del contatto
        Macrocategoria: Account. Z_Macrocategoria__c
    **/
    public static String setBody(wrapperCred wrCre){

        List<Contact> contObjlist = [
                SELECT Id, Name, Email, Account.Z_Macrocategoria__c,ADSF__HouseNumber__c,
                        Account.Z_Codice_Fiscale__c,Account.Name,Z_MansioneBT__c,MailingCountry,Z_Privacy__c,Account.Z_Punteggio_MHPro__c,
                        AccountId,LastName,Z_MacroCat__c,Z_Cellulare__c,MailingStreet,Z_Informativa_Privacy__c,Account.Z_Partita_IVA__c,
                        MailingPostalCode,MailingState,MailingCity,Z_Telefono__c,Account.Z_Classe_MyHome__c,Account.Z_Punteggio__c,
                        FirstName,Z_PrivacyPubblicita__c
                FROM Contact
                WHERE Email =: wrCre.userObj.Email];

        Contact contObj = !contObjlist.isEmpty() ? contObjlist[0] : null;

        List<Z_PortalUser__c> portalUser = [SELECT Z_Contatto__c FROM Z_PortalUser__c WHERE Z_Login__c =: wrCre.userObj.Email];

        System.debug('Dentro createJSONPayment');	
        JSONGenerator gen = JSON.createGenerator(true);

        gen.writeStartObject();
            gen.writeFieldName('user_info');
            gen.writeStartObject();
                gen.writeStringField('ID_OPPORTUNITY', wrCre.oppId);
                gen.writeStringField('ID_SF_LEAD', '');
                if(contObj != null) {
                    if(contObj.ADSF__HouseNumber__c != null) gen.writeStringField('CIVICO', contObj.ADSF__HouseNumber__c);
                    if(contObj.Z_MansioneBT__c != null) gen.writeStringField('MANSIONE', contObj.Z_MansioneBT__c);
                    if(contObj.MailingCountry != null) gen.writeStringField('COUNTRY', contObj.MailingCountry);
                    if(contObj.Z_Privacy__c != null) gen.writeStringField('PRIVACY_TRATDATI', contObj.Z_Privacy__c);
                    if(contObj.LastName != null) gen.writeStringField('COGNOME', contObj.LastName);
                    if(contObj.Z_MacroCat__c != null) gen.writeStringField('CATEGORIA_ID', contObj.Z_MacroCat__c);
                    if(contObj.Z_Cellulare__c != null) gen.writeStringField('CELLULARE', contObj.Z_Cellulare__c);
                    if(contObj.MailingStreet != null) gen.writeStringField('INDIRIZZO', contObj.MailingStreet);
                    if(contObj.Z_Informativa_Privacy__c != null) gen.writeStringField('INFO_PRIVACY', contObj.Z_Informativa_Privacy__c);
                    if(contObj.MailingPostalCode != null) gen.writeStringField('CAP', contObj.MailingPostalCode);
                    if(contObj.MailingState != null) gen.writeStringField('PROVINCIA', contObj.MailingState);
                    if(contObj.MailingCity != null) gen.writeStringField('LOCALITA', contObj.MailingCity);
                    if(contObj.Z_Telefono__c != null) gen.writeStringField('TELEFONO', contObj.Z_Telefono__c);
                    if(contObj.FirstName != null) gen.writeStringField('NOME', contObj.FirstName);
                    if(contObj.Z_PrivacyPubblicita__c != null) gen.writeStringField('PRIVACY_MATPUB', contObj.Z_PrivacyPubblicita__c);
                    if(contObj.AccountId != null) gen.writeStringField('ID_SF_ACCOUNT', contObj.AccountId);

                    if(contObj.Account != null) {
                        if(contObj.Account.Z_Macrocategoria__c != null) gen.writeStringField('Macrocategoria', contObj.Account.Z_Macrocategoria__c);
                        if(contObj.Account.Z_Codice_Fiscale__c != null) gen.writeStringField('CODICE_FISCALE', contObj.Account.Z_Codice_Fiscale__c);
                        if(contObj.Account.Name != null) gen.writeStringField('NOME_AZIENDA', contObj.Account.Name);
                        if(contObj.Account.Z_Partita_IVA__c != null) gen.writeStringField('PARTITA_IVA', contObj.Account.Z_Partita_IVA__c);
                        if(contObj.Account.Z_Classe_MyHome__c != null) gen.writeStringField('CLASSE_MYHOME', contObj.Account.Z_Classe_MyHome__c);
                        if(contObj.Account.Z_Punteggio_MHPro__c != null) gen.writeStringField('PUNTEGGIO_MHPRO', String.valueOf(contObj.Account.Z_Punteggio_MHPro__c));
                        if(contObj.Account.Z_Punteggio__c != null) gen.writeStringField('PUNTEGGIO_MHWEB', String.valueOf(contObj.Account.Z_Punteggio__c));
                    }
                }
                if(!portalUser.isEmpty()){
                    if(portalUser[0].Z_Contatto__c != null) gen.writeStringField('ID_SF_CONTACT', portalUser[0].Z_Contatto__c);
                }

                gen.writeStringField('ID_SF_LEAD', '');
                gen.writeStringField('FTC_MAIL', '');
                gen.writeStringField('FTC', '');
                gen.writeStringField('CONVERTED_LEAD_ID', '');
                gen.writeStringField('IS_CONVERTED_LEAD', 'false');
                gen.writeStringField('VERIFICA_MACROCATEGORIA', 'false');
                gen.writeStringField('longTermAuthenticationRequestTokenUsed', 'false');
                gen.writeStringField('isFromNewLogin', 'true');
                gen.writeStringField('WEB_PORTAL', 'true');
                gen.writeStringField('authenticationDate', String.valueOf(System.now()));

            gen.writeEndObject();
        gen.writeEndObject();

        return gen.getAsString();
    }

    public static User getUser(){

        return [SELECT Id, Email, Z_Cod_FTC_RM__c FROM User WHERE Id =: UserInfo.getUserId()];
    }

    public static String generateRandomToken(Integer len){
        String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
        String randStr = '';
        Integer strLength = len;
        while (randStr.length() < strLength) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randStr += chars.substring(idx, idx+1);
        }
        System.debug('randStr: ' + randStr);
        return randStr;
    }

    public static HttpResponse doCallout(String method, String endpoint, String body, Map<String, String> headers) {
                
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod(method);
        req.setTimeout(120000);
        if (String.isNotBlank(body))
            req.setBody(body);
        if (headers <> null) {
            for (String key : headers.keySet())
                req.setHeader(key, headers.get(key));
        }
        system.debug('body: ' + req.getBody());
        HttpResponse res= new HttpResponse();
        res = h.send(req);
        return res;
    }
    
    /*
    public class wrapperUserInfo{
        public wrapperDetails user_info;
    }
    
    public class wrapperDetails{
        public String ID_SF_LEAD;
        public String CIVICO;
        public String CODICE_FISCALE;
        public String NOME_AZIENDA;
        public String MANSIONE;
        public String FTC_MAIL;
        public String COUNTRY;
        public String PRIVACY_TRATDATI;
        public String PUNTEGGIO_MHPRO;
        public String IS_CONVERTED_LEAD;
        public String ID_SF_ACCOUNT;
        public String VERIFICA_MACROCATEGORIA;
        public String longTermAuthenticationRequestTokenUsed;
        public String isFromNewLogin;
        public String authenticationDate;
        public String COGNOME;
        public String CATEGORIA_ID;
        public String CELLULARE;
        public String INDIRIZZO;
        public String INFO_PRIVACY;
        public String PARTITA_IVA;
        public String CAP;
        public String PROVINCIA;
        public String FTC;
        public String LOCALITA;
        public String TELEFONO;
        public String CLASSE_MYHOME;
        public String CONVERTED_LEAD_ID;
        public String ID_SF_CONTACT;
        public String PUNTEGGIO_MHWEB;
        public String NOME;
        public String PRIVACY_MATPUB;
        public String WEB_PORTAL;

    }
    
    public static setBodyWrapper(){
        
        wrapperUserInfo wr = new wrapperUserInfo();
        wrapperDetails wrDet = new wrapperDetails();
        wrDet.ID_SF_LEAD='';
        wrDet.CIVICO='';
        wrDet.CODICE_FISCALE='';
        wrDet.NOME_AZIENDA='Giova';
        wrDet.MANSIONE='Titolare/Amministratore';
        wrDet.FTC_MAIL='alessandro.agliati@bticino.it.invalid';
        wrDet.COUNTRY='IT';
        wrDet.PRIVACY_TRATDATI='Y';
        wrDet.PUNTEGGIO_MHPRO='';
        wrDet.IS_CONVERTED_LEAD='true';
        wrDet.ID_SF_ACCOUNT='0013N00000ZuBNhQAN';
        wrDet.VERIFICA_MACROCATEGORIA='false';
        wrDet.longTermAuthenticationRequestTokenUsed='false';
        wrDet.isFromNewLogin='true';
        wrDet.authenticationDate='2020-12-15T01:22:23.063+01:00';
        wrDet.COGNOME='Benedetto';
        wrDet.CATEGORIA_ID='RIV';
        wrDet.CELLULARE='';
        wrDet.INDIRIZZO='Via Pisa';
        wrDet.INFO_PRIVACY='2.0';
        wrDet.PARTITA_IVA='IT48679140524';
        wrDet.CAP='20093';
        wrDet.PROVINCIA='MI';
        wrDet.FTC='ALESSANDRO AGLIATI';
        wrDet.LOCALITA='Sesto san giovanni';
        wrDet.TELEFONO='';
        wrDet.CLASSE_MYHOME='';
        wrDet.CONVERTED_LEAD_ID='00Q3N000002JV6vUAG';
        wrDet.ID_SF_CONTACT='0033N00000SbMVmQAN';
        wrDet.PUNTEGGIO_MHWEB='0';
        wrDet.NOME='Giovanni';
        wrDet.PRIVACY_MATPUB='N';
        wrDet.WEB_PORTAL='';
        wr.user_info = wrDet;
        String body1 = JSON.serialize(wr);
        System.debug('@@@@@body1: ' + body1);
    }*/

}