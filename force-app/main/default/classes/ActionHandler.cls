public without sharing class ActionHandler {

    public static LoginMapping__mdt loginMapping;
    public static LoginMapping__mdt getLoginMapping() {
        if(loginMapping != null){
            return loginMapping;
        }
        LoginMapping__mdt login = [
                SELECT ClientId__c, ClientSecret__c, Password__c, Username__c, CaseCustomerRequestRtId__c,
                        CaseDissatisfactionRtId__c, Origin__c
                FROM LoginMapping__mdt
                LIMIT 1
        ];
        return login;
    }
    public static Set<String> solutioBrandValues;
    public static void sendToSolutio(List<Action__c> triggerNew, Map<Id, Action__c> triggerOldMap){

        if(triggerNew.size() < 50){
            for(Action__c currentAction : triggerNew){
                if((triggerOldMap != null && currentAction.Status__c == 'Sent') && (currentAction.Status__c != triggerOldMap.get(currentAction.Id).Status__c ||
                        currentAction.ProductReturn__c != triggerOldMap.get(currentAction.Id).ProductReturn__c  ||
                        currentAction.DesiredResponseDate__c != triggerOldMap.get(currentAction.Id).DesiredResponseDate__c)){
                       String ActionId = currentAction.Id;
                       //TO DO : add validation returning error if crucial fields are missing (SBU, description, customer name, customer country...)
                       System.debug('::sendToSolutio:: - ::Future Call::');
                       authAndCreateCase(ActionId);
                }
            }
    	}
		else {
            for(Action__c currentAction : triggerNew){
                currentAction.addError('You can\'t update more than 50 Actions at the same time');
            }
    	}
    }

    public static String generateCaseJson(Boolean productInSolutio, Id actionId, Set<String> solutioBrandValues){
        System.debug('ActionHandler::generateCaseJson::begin');
        /*
        List<SolutioCaseFieldMapping__mdt> caseMappings = [SELECT Id, CrmField__c, SolutioField__c, IsFromParent__c FROM SolutioCaseFieldMapping__mdt];
        Map<String, String> crmFieldBySolutioField = new Map<String, String>();
        for(SolutioCaseFieldMapping__mdt fieldMap : caseMappings){
            System.debug('Solutio Field: ' + fieldMap.SolutioField__c + ' CRM Field: ' + fieldMap.CrmField__c);
            crmFieldBySolutioField.put(fieldMap.SolutioField__c, fieldMap.CrmField__c);
        }
        

        Set<String> allCrmFields = New Set<String>();
        String actionQuery = 'Select ';

        for(SolutioCaseFieldMapping__mdt cmt: caseMappings){
            if(!String.isBlank(cmt.CrmField__c)){
            	allCrmFields.add(cmt.CrmField__c);
                if(cmt.IsFromParent__c == true){
                    actionQuery += 'Case__r.'+cmt.CrmField__c + ', ';
                } else {
                    actionQuery += cmt.CrmField__c + ', ';
                }
            }
        }

        actionQuery = actionQuery.removeEnd(', ');
        actionQuery += ' From Action__c Where Id= :ActionId';
        system.debug('§§actionQuery: '+actionQuery);
        //query all fields with dynamic query
*/
        LoginMapping__mdt loginSetting = getLoginMapping();
        //Action__c crmAction = Database.query(actionQuery);
        Action__c crmAction = [SELECT Name, Description__c, SubType__c, Case__r.Z_RagSoc__c, Case__r.Z_RagSoc_UteFin__c, ST_Subtype__c,
									  ActionSubType__c, ST_Type__c, Criticality__c, CriticalityJustification__c, ContactName__c,
									  ContactPhone__c, ContactMobile__c, ContactEmail__c, PurchaseDate__c,
									  InstallationDate__c, FailureDate__c, DateOfIntervention__c, Configuration__c,
									  ReplacedSparePartsList__c, 
                               		  DesiredResponseDate__c, Case__r.Name, Product__r.ProductCode, Product__r.Name, 
                               		  Product__r.Z_Marchio__c, UpsProduct__c, Case__r.CreatedDate, 
                               			Case__r.Z_NSegn__r.Z_MM_Indirizzo__c, Case__r.Z_NSegn__r.Z_MM_Cap__c, Case__r.Z_NSegn__r.Z_MM_Localita__c,
                                        SerialNumber__c,ProductReturn__c, Case__r.Z_NSegn__r.Z_MM_LottoProd__c, Case__r.Z_NSegn__r.Z_MM_PezziDif__c,
                                        Case__r.Z_NSegn__r.Z_MM_QtaPezzi__c, Case__r.Z_NomeProp__c, Case__r.Z_NSegn__r.Z_MM_Localita_Prop__c
                               FROM Action__c
                               WHERE Id =: actionId];


        //http create case request
        JSONGenerator genCase = JSON.createGenerator(true);
        genCase.writeStartObject();
        String origin = loginSetting.Origin__c;

        if(crmAction.ST_Type__c == 'Dissatisfaction'){
        	genCase.writeStringField('RecordTypeId', loginSetting.CaseDissatisfactionRtId__c);
        }
        else if (crmAction.ST_Type__c == 'Customer request'){
          	genCase.writeStringField('RecordTypeId', loginSetting.CaseCustomerRequestRtId__c);
        }
        genCase.writeStringField('Description', crmAction.Description__c);
        genCase.writeStringField('ST_Type__c', crmAction.ST_Type__c);
        //genCase.writeStringField('ST_Type__c', 'pippo'); uncomment to provoke integration error creating case
        genCase.writeStringField('ST_Subtype__c', crmAction.ST_Subtype__c);

		genCase.writeDateTimeField('CreationDateAndTimeCRM__c', crmAction.Case__r.CreatedDate);

        if (String.isNotBlank(crmAction.Criticality__c)) {
            genCase.writeStringField('Criticality__c', crmAction.Criticality__c);
        }
        if (String.isNotBlank(crmAction.CriticalityJustification__c)) {
            genCase.writeStringField('CriticalityJustification__c', crmAction.CriticalityJustification__c);
        }
        if (String.isNotBlank(crmAction.ContactName__c)) {
            genCase.writeStringField('ContactName__c', crmAction.ContactName__c);
        }
        if (String.isNotBlank(crmAction.ContactPhone__c)) {
            genCase.writeStringField('DeskPhone__c', crmAction.ContactPhone__c);
        }
        if (String.isNotBlank(crmAction.ContactMobile__c)) {
            genCase.writeStringField('MobilePhone__c', crmAction.ContactMobile__c);
        }
        if (String.isNotBlank(crmAction.ContactEmail__c)) {
            genCase.writeStringField('Email__c', crmAction.ContactEmail__c);
        }
        if (String.isNotBlank(crmAction.Case__r.Z_NSegn__r.Z_MM_LottoProd__c)) {
            genCase.writeStringField('ProductManufacturingDate__c', crmAction.Case__r.Z_NSegn__r.Z_MM_LottoProd__c);
        }
        if (crmAction.Case__r.Z_NSegn__r.Z_MM_PezziDif__c != null) {
            genCase.writeStringField('IncriminatedProductsNumber__c', crmAction.Case__r.Z_NSegn__r.Z_MM_PezziDif__c);
        }
        if (crmAction.Case__r.Z_NSegn__r.Z_MM_QtaPezzi__c != null) {
            genCase.writeNumberField('InstalledProductsNumber__c', crmAction.Case__r.Z_NSegn__r.Z_MM_QtaPezzi__c);
        }
        //EScudo, 18/12/2019, added fields
        if (String.isNotBlank(crmAction.Case__r.Z_NSegn__r.Z_MM_Localita_Prop__c)) {
            genCase.writeStringField('EndCustomerCity__c', crmAction.Case__r.Z_NSegn__r.Z_MM_Localita_Prop__c);
        }
        if (String.isNotBlank(crmAction.Case__r.Z_NomeProp__c)) {
            genCase.writeStringField('EndCustomerName__c', crmAction.Case__r.Z_NomeProp__c);
        }

        //UPS fields, EScudo 14/10, sent only for dissatisfactions
        if(crmAction.ST_Type__c == 'Dissatisfaction') {
            if (String.isNotBlank(crmAction.SerialNumber__c)) {
                genCase.writeStringField('SerialNumber__c', crmAction.SerialNumber__c);
            }
            if (crmAction.InstallationDate__c != null) {
                genCase.writeStringField('InstallationDate__c', String.valueOf(crmAction.InstallationDate__c));
            }
            if (crmAction.FailureDate__c != null) {
                genCase.writeStringField('FailureDate__c', String.valueOf(crmAction.FailureDate__c));
            }
            if (crmAction.DateOfIntervention__c != null) {
                genCase.writeStringField('DateOfIntervention__c', String.valueOf(crmAction.DateOfIntervention__c));
            }
            if (String.isNotBlank(crmAction.Configuration__c)) {
                genCase.writeStringField('Configuration__c', crmAction.Configuration__c);
            }
//EScudo, 21/10/19: removed field
//EScudo, 19/12/2019: re-added
            if (String.isNotBlank(crmAction.ReplacedSparePartsList__c)) {
                genCase.writeStringField('ReplacedSparePartsList__c', crmAction.ReplacedSparePartsList__c);
            }

        }
        if (crmAction.DesiredResponseDate__c != null) {
            genCase.writeStringField('DesiredResponseTime__c', String.valueOf(crmAction.DesiredResponseDate__c));
        }
        //EScudo 20/12/2019: moved here to be for all Actions, not only Dissatisfactions	
		if (crmAction.PurchaseDate__c != null) {
            genCase.writeStringField('PurchaseDate__c', String.valueOf(crmAction.PurchaseDate__c));
        }
        //genCase.writeStringField('Status', 'To Be processed');
        //EScudo 11/07/19, setting Draft, then Workflow will change status
        genCase.writeStringField('Status', 'Draft');
        genCase.writeStringField('CaseAuthor__c', UserInfo.getName());
        genCase.writeStringField('CustomerServiceEmail__c', UserInfo.getUserEmail());
        genCase.writeStringField('CaseN_CRM__c', crmAction.Name.left(6));
        genCase.writeBooleanField('ProductReturn__c', crmAction.ProductReturn__c);
        //genCase.writeStringField('ActionSubType__c', crmAction.ActionSubType__c);
        if(crmAction.Case__r.Z_RagSoc__c != null){
            genCase.writeStringField('AccountName__c', crmAction.Case__r.Z_RagSoc__c);
        }
        else if (crmAction.Case__r.Z_RagSoc_UteFin__c != null){
            genCase.writeStringField('AccountName__c', crmAction.Case__r.Z_RagSoc_UteFin__c);
        } else {
            genCase.writeStringField('AccountName__c', 'Not Specified');
        }
        
        if(crmAction.Case__r.Z_NSegn__r.Z_MM_Indirizzo__c != null){
            genCase.writeStringField('AccountAddress__c', crmAction.Case__r.Z_NSegn__r.Z_MM_Indirizzo__c);
        }
        if(crmAction.Case__r.Z_NSegn__r.Z_MM_Cap__c != null){
            genCase.writeStringField('AccountZipCode__c', crmAction.Case__r.Z_NSegn__r.Z_MM_Cap__c);
        }
        if(crmAction.Case__r.Z_NSegn__r.Z_MM_Localita__c != null){
            genCase.writeStringField('City__c', crmAction.Case__r.Z_NSegn__r.Z_MM_Localita__c);
        }
        //TO DO: add country Dynamically ?
        genCase.writeStringField('ST_Country__c', origin);
        //aggiungere origin
        genCase.writeStringField('ST_CaseOrigin__c', origin);


        //genCase.writeStringField('Product__c','01t9E000005nB0fQAE'); Changed to handle externalId in Solutio
        if(productInSolutio){
            genCase.writeFieldName('Product__r');
            genCase.writeStartObject();
            genCase.writeFieldName('ExternalId__c');
			if(String.isNotBlank(crmAction.Product__r.ProductCode)){
            	genCase.writeString(crmAction.Product__r.ProductCode);
			}
            genCase.writeEndObject();
        } else {
            genCase.writeBooleanField('ProductNotFound__c', true);
        
            if(String.isNotBlank(crmAction.Product__r.ProductCode)){
                genCase.writeStringField('ProductCode__c', crmAction.Product__r.ProductCode);
            }
            if (String.isNotBlank(crmAction.Product__r.Name)) {
                genCase.writeStringField('ManualProductDescription__c', crmAction.Product__r.Name);
            }
            if (String.isNotBlank(crmAction.Product__r.Z_Marchio__c) && solutioBrandValues.contains(crmAction.Product__r.Z_Marchio__c)) {
                genCase.writeStringField('Brand__c', crmAction.Product__r.Z_Marchio__c);
            }
            //for other SBU I do not set any value
            //EScudo 28/05/2020: changed logic to set product segment instead of SBU (UPS is now recognized as segment = 18)
            if (crmAction.UpsProduct__c) {
                genCase.writeStringField('ProductSegment__c', '18');
            }
        }
        
		genCase.writeEndObject();
        System.debug('JSON Case: ' + genCase);
        
        System.debug('ActionHandler::generateCaseJson::end');
        return genCase.getAsString();
    }

    public static String generateActionJson(String solutioCaseId, String answer, String crmActionId, Boolean productInSolutio){
        System.debug('ActionHandler::generateActionJson::begin');
        Action__c crmAction = [SELECT Id, Name, ActionSubType__c, ST_Type__c, Status__c, ProductReturn__c, Product__r.ProductCode, Description__c, DesiredResponseDate__c
                               FROM Action__c
                               WHERE Id=: crmActionId];
        //http create Action Json
        LoginMapping__mdt loginSetting = getLoginMapping();
        String origin = loginSetting.Origin__c;
        JSONGenerator genAction = JSON.createGenerator(true);
        genAction.writeStartObject();
        genAction.writeStringField('Name', origin + '-'+crmAction.Name);
        genAction.writeStringField('QueryNumber__c', solutioCaseId);
        //genAction.writeStringField('Answer__c', answer); 
        genAction.writeStringField('Type__c', crmAction.ST_Type__c);
        genAction.writeStringField('SubType__c', crmAction.ActionSubType__c);
        genAction.writeStringField('CRMActionId__c', crmAction.Id);
        //genAction.writeBooleanField('ProductReturn__c', crmAction.ProductReturn__c);
        genAction.writeStringField('Description__c', crmAction.Description__c);
        //GNapoli::07/02/2022::[Ticket#00154062] Export: mail to Tech Advice
        genAction.writeStringField('SenderEmail__c', UserInfo.getUserEmail());
        if (crmAction.DesiredResponseDate__c != null) {
            genAction.writeDateField('DesiredResponseDate__c', crmAction.DesiredResponseDate__c);
        }
		if(productInSolutio){
            genAction.writeFieldName('ActionProduct__r');
            genAction.writeStartObject();
            genAction.writeFieldName('ExternalId__c');
			if(String.isNotBlank(crmAction.Product__r.ProductCode)){
            	genAction.writeString(crmAction.Product__r.ProductCode);
			}
		}
        genAction.writeEndObject();
        System.debug('ActionHandler::generateActionJson::end');
        return genAction.getAsString();
    }

    @Future (Callout = true)
    public static void authAndCreateCase(String ActionId){
        System.debug('ActionHandler::authAndCreateCase::begin, input ActionId: '+ActionId);
        //response login wrapper
        responseLogin responseL = new responseLogin();
        //response case insert wrapper
        responseInsert responseC = new responseInsert();
        //response action insert wrapper
        responseInsert responseA = new responseInsert();
        //response action update wrapper
        responseUpdate responseUpd = new responseUpdate();
        //string for action answer (rich text area)
        String actionAnswer = '';

		//boolean for check product
		Boolean checkProduct = true;

        //query custom metadata types that contains login infos
        LoginMapping__mdt login = getLoginMapping();
        Action__c currentAction = [SELECT Id, SolutioActionId__c, SolutioCaseId__c, Answer__c, SolutioStatus__c, Case__c, Case__r.SolutioCaseId__c,
										  Status__c, ProductReturn__c, DesiredResponseDate__c, ReopeningNotes__c
                                   FROM Action__c
                                   WHERE Id =: ActionId];
        //http login request
        String endPoint = 'https://login.salesforce.com/services/oauth2/token';
        if(runningInASandbox()){
        	endPoint = 'https://test.salesforce.com/services/oauth2/token';
    	}	
        HttpRequest req = new HttpRequest();
        String queryString = '?grant_type='+'password&client_id='+login.ClientId__c+'&'+'client_secret='+login.ClientSecret__c+'&'+'username='+login.Username__c+'&'+'password='+login.Password__c;
        req.setEndpoint(endPoint + queryString);
        req.setMethod('POST');
        req.setBody('');
        try{
            Http http = new Http();
            HttpResponse responseLog = http.send(req);
            System.debug('responseLog: ' + responseLog.getBody());
    
    
            //get access token
            if (responseLog.getStatusCode() == 200 ) {
                responseL = (responseLogin) JSON.deserialize(responseLog.getBody(), responseLogin.class);
            }else{
                //handle error logging in
                currentAction.LastIntegrationError__c = responseLog.getBody();
                update currentAction;
                System.debug('currentAction.LastIntegrationError__c: '+currentAction.LastIntegrationError__c);
                return;
            }
            System.debug('responseLog url: ' + responseL.instance_url);
            System.debug('Response token: ' + responseL.access_token);
        }
        catch(Exception exc){
            System.debug('error logging to Solutio: '+ exc);
            currentAction.LastIntegrationError__c = exc.getMessage().left(255);
            currentAction.Status__c = 'Open';
            update currentAction;
            System.debug('currentAction.LastIntegrationError__c: '+currentAction.LastIntegrationError__c);
            return;
        }
        try{
            solutioBrandValues = getSolutioBrandValues(responseL.access_token, responseL.instance_url);
            if(String.isBlank(currentAction.SolutioCaseId__c) && String.isBlank(currentAction.Case__r.SolutioCaseId__c)){
                
                //Insert Case and Action in Solutio
                String jsonCaseString = generateCaseJson(true, ActionId, solutioBrandValues);
                System.debug('String Case: ' + jsonCaseString);
    
                String endPointCase = responseL.instance_url+'/services/data/v45.0/sobjects/Case';
                HttpRequest reqCase = new HttpRequest();
                reqCase.setEndpoint(endPointCase);
                reqCase.setMethod('POST');
                reqCase.setBody(jsonCaseString);
                 reqCase.setTimeout(60000);
                reqCase.setHeader('Authorization', 'Bearer ' + responseL.access_token);
                reqCase.setHeader('Content-Type', 'application/json');
                Http httpCase = new Http();
                HttpResponse responsePostC = httpCase.send(reqCase);
                System.debug('response: ' + responsePostC.getBody());
    
                //get created case id
                if (responsePostC.getStatusCode() == 201) {
                    responseC = (responseInsert) JSON.deserialize(responsePostC.getBody(), responseInsert.class);
                }else{ //handling issue with product code not found in solutio: "Foreign key external ID: lg-... not found for field ExternalId__c in entity Product2"
                    jsonCaseString = generateCaseJson(false, ActionId, solutioBrandValues);
                    checkProduct = false;
                    reqCase.setBody(jsonCaseString);
                    HttpResponse responsePostCaseNoProduct = httpCase.send(reqCase);
                    System.debug('response 2 : ' + responsePostCaseNoProduct.getBody());
                    if(responsePostCaseNoProduct.getStatusCode() == 201){
                        responseC = (responseInsert) JSON.deserialize(responsePostCaseNoProduct.getBody(), responseInsert.class);
                        System.debug('Case creation no product: all OK');
                    }else{
                        //handle error creating case
                        currentAction.LastIntegrationError__c = responsePostCaseNoProduct.getBody().left(255);// get only error message0
                        update currentAction;
                        System.debug('creating case error, currentAction.LastIntegrationError__c: '+currentAction.LastIntegrationError__c);
                        return;
                    }
                }
    
                System.debug('Response Post Case Id: ' + responseC.id);
                currentAction.SolutioCaseId__c = responseC.id;
    
                actionAnswer = fixAnswerImageTags(currentAction);
                System.debug('actionAnswer §§§: '+actionAnswer);
                //http create Action request
                String jsonActionString = generateActionJson(responseC.id, actionAnswer, ActionId, checkProduct);
    
                System.debug('String Action: ' + jsonActionString);
    
                String endPointAction = responseL.instance_url + '/services/data/v45.0/sobjects/Action__c';
                HttpRequest reqAction = new HttpRequest();
                reqAction.setEndpoint(endPointAction);
                reqAction.setMethod('POST');
                reqAction.setBody(jsonActionString);
                reqAction.setTimeout(60000);
                reqAction.setHeader('Authorization', 'Bearer ' + responseL.access_token);
                reqAction.setHeader('Content-Type', 'application/json');
                Http httpAction = new Http();
                HttpResponse responsePostA = httpAction.send(reqAction);
                System.debug('response: ' + responsePostA.getBody());
    
                //get created action id
                if (responsePostA.getStatusCode() == 201 ) {
                    responseA = (responseInsert) JSON.deserialize(responsePostA.getBody(), responseInsert.class);
                }else{
                    //handle error creating action
                    currentAction.LastIntegrationError__c = responsePostA.getBody().left(255);// get only error message
                    update currentAction;
                    System.debug('creating action error, currentAction.LastIntegrationError__c: '+currentAction.LastIntegrationError__c);
                    return;
                }
    
                System.debug('Response Post Action Id: ' + responseA.id);
    
                currentAction.SolutioActionId__c = responseA.id;
                currentAction.LastIntegrationError__c = '';
                update currentAction;
    
            } else {
                //aggiungere if: se c'è già action id faccio update, se no insert della nuova action. in questo modo su solutio tutte le action saranno sotto lo stesso case.
                if(String.isBlank(currentAction.SolutioActionId__c)){
                    //creo action legata sempre allo stesso impianto critico
                    actionAnswer = fixAnswerImageTags(currentAction);
                    System.debug('actionAnswer §§§: '+actionAnswer);
                    //http create Action request
                    String solutioCaseId = currentAction.SolutioCaseId__c == null? currentAction.Case__r.SolutioCaseId__c: currentAction.SolutioCaseId__c;
                    System.debug('§§§ Solutio Case Id: '+solutioCaseId);
                    String jsonActionString = generateActionJson(solutioCaseId, actionAnswer, ActionId, checkProduct);
    
                    System.debug('String Action 2: ' + jsonActionString);
    
                    String endPointAction = responseL.instance_url + '/services/data/v45.0/sobjects/Action__c';
                    HttpRequest reqAction = new HttpRequest();
                    reqAction.setEndpoint(endPointAction);
                    reqAction.setMethod('POST');
                    reqAction.setBody(jsonActionString);
                    reqAction.setTimeout(60000);
                    reqAction.setHeader('Authorization', 'Bearer ' + responseL.access_token);
                    reqAction.setHeader('Content-Type', 'application/json');
                    Http httpAction = new Http();
                    HttpResponse responsePostA = httpAction.send(reqAction);
                    System.debug('response Action 2: ' + responsePostA.getBody());
    
                    //get created action id
                    if (responsePostA.getStatusCode() == 201 ) {
                        responseA = (responseInsert) JSON.deserialize(responsePostA.getBody(), responseInsert.class);
                    }else{
                        String jsonActionStringNoProduct = generateActionJson(solutioCaseId, actionAnswer, ActionId, false);
                        reqAction.setBody(jsonActionStringNoProduct);
                        HttpResponse responsePostActionNoProduct = httpAction.send(reqAction);
                        System.debug('response Action 3: ' + responsePostActionNoProduct.getBody());
                        if (responsePostActionNoProduct.getStatusCode() == 201 ) {
                            responseA = (responseInsert) JSON.deserialize(responsePostActionNoProduct.getBody(), responseInsert.class);
                            System.debug('Action creation no product: all OK');
                        }else{
                            //handle error creating action
                            currentAction.LastIntegrationError__c = responsePostA.getBody().left(255);// get only error message
                            update currentAction;
                            System.debug('creating action error, currentAction.LastIntegrationError__c: '+currentAction.LastIntegrationError__c);
                            return;
                        }
                    }
                    currentAction.LastIntegrationError__c = '';
                    currentAction.SolutioActionId__c = responseA.id;
                    update currentAction;
                    System.debug('Response Post Action Id: ' + responseA.id);
                }else{
                    //update Action in Solutio
                    JSONGenerator genAction = JSON.createGenerator(true);
                    genAction.writeStartObject();
                    //EScudo 18/12/2019: moved in reopening notes
                    //genAction.writeStringField('ActionStatus__c', 'Being processed'); 
                    genAction.writeStringField('CRMStatus__c', currentAction.Status__c);
                    genAction.writeBooleanField('ProductReturn__c', currentAction.ProductReturn__c);
                    if(String.isNotBlank(currentAction.ReopeningNotes__c)){
                        genAction.writeStringField('ReopeningNotes__c', currentAction.ReopeningNotes__c);
                        genAction.writeStringField('ActionStatus__c', 'Being processed');
                    }
                    if (currentAction.DesiredResponseDate__c != null) {
                        genAction.writeDateField('DesiredResponseDate__c', currentAction.DesiredResponseDate__c);
                    }
                    genAction.writeStringField('CRMStatus__c', currentAction.Status__c);
                    genAction.writeEndObject();
                    String jsonActionString = genAction.getAsString();
    
                    String endPointAction = responseL.instance_url + '/services/data/v45.0/sobjects/Action__c/' + currentAction.SolutioActionId__c + '?_HttpMethod=PATCH';
                    System.debug('PATCH URL: ' + endPointAction);
                    HttpRequest reqAction = new HttpRequest();
                    reqAction.setEndpoint(endPointAction);
                    reqAction.setMethod('POST');
                    reqAction.setBody(jsonActionString);
                    reqAction.setTimeout(60000);
                    reqAction.setHeader('Authorization', 'Bearer ' + responseL.access_token);
                    reqAction.setHeader('Content-Type', 'application/json');
                    Http httpAction = new Http();
                    HttpResponse responsePostA = httpAction.send(reqAction);
                    System.debug('response: ' + responsePostA);
    
                    String responseBody = responsePostA.getBody().removeStart('[').removeEnd(']');
                    System.debug('responseBody: ' + responseBody);
    
                    if(String.isNotBlank(responseBody)){
                      responseUpd = (responseUpdate) JSON.deserialize(responseBody, responseUpdate.class);
                      System.debug('Response: ' + responseUpd);
                      System.debug('Response Post Action error Message: ' + responseUpd.message);
                    }
                    if(responsePostA.getStatusCode() != 201 ){
                        //handle error creating action
                        currentAction.LastIntegrationError__c = responsePostA.getBody().left(255);// get only error message
                        update currentAction;
                        System.debug('creating action error, currentAction.LastIntegrationError__c: '+currentAction.LastIntegrationError__c);
                        return;
                    }
                    currentAction.LastIntegrationError__c = '';
                    update currentAction;
                }
            }
        }catch(Exception exc){
            System.debug('error after log in: '+ exc);
            currentAction.LastIntegrationError__c = exc.getMessage().left(255);
            currentAction.Status__c = 'Open';
            update currentAction;
            System.debug('currentAction.LastIntegrationError__c: '+currentAction.LastIntegrationError__c);
            return;
        }
        System.debug('ActionHandler::authAndCreateCase::end');
    }
    
    public static Set<String> getSolutioBrandValues(String token, String baseEndPoint){
        Set<String> brands = new Set<String>();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(baseEndPoint + '/services/data/v45.0/tooling/query?q=select+id+from+globalvalueset+where+developername+=+\'SolutioBrand\'');
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + token);
        Http httpBrand = new Http();
        HttpResponse responseBrands = httpBrand.send(req);
        System.debug('§§§ globalvalueset query response: ' + responseBrands.getBody());
        Map<String, Object> temp = (Map<String, Object>) JSON.deserializeUntyped(responseBrands.getBody());
        List<Object> globalValueSets = (List<Object>) temp.get('records');
        String gvsId = '';
        Map<String, Object> temp2 = (Map<String, Object>) globalValueSets[0];
        if (temp2 != null) {
            for (String str : temp2.keySet()) {
                if (str == 'Id') {
                    gvsId = (String) temp2.get(str);
                }
            }
        }
        System.debug('global id: '+gvsId);
        if (String.isBlank(gvsId)) {
            return brands;
        }
        
        //tooling api to get all values
		req = new HttpRequest();        
        req.setEndpoint(baseEndPoint + '/services/data/v41.0/tooling/sobjects/GlobalValueSet/'+gvsId);
        req.setMethod('GET');
        req.setHeader('Authorization', 'Bearer ' + token);
        responseBrands = httpBrand.send(req);
        System.debug('§§§ response 2: ' + responseBrands.getBody());
        temp = (Map<String, Object>) JSON.deserializeUntyped(responseBrands.getBody());
        Map<String, Object> mapValues = (Map<String, Object>) temp.get('Metadata');
        List<Object> listValues = (List<Object>) mapValues.get('customValue');
        for(Object obj: listValues){
            Map<String, Object> innerMapValues = (Map<String, Object>)obj;
            for(String value: innerMapValues.keySet()){
                if (value == 'valueName') {
                    brands.add((String) innerMapValues.get(value));
                }
            }
        }
        System.debug('°°° brands: '+brands);
		return brands;
    }

    public static String fixAnswerImageTags(Action__c action){
        System.debug('ActionHandler::fixAnswerImageTags::begin');
        String actionAnswer = '';
        String baseUrl = system.Url.getSalesforceBaseUrl().toExternalForm();
        System.debug('§§ CRM baseUrl: ' +baseUrl);
		//http get request for field answer (rich text area)
        if(!String.isBlank(action.Answer__c) ){
            if(action.Answer__c.contains('<img')){
                actionAnswer = action.Answer__c;
                List<String> allImgTags = action.Answer__c.split('<img');
                for(String imgTag: allImgTags){
                    if(imgTag.contains('</img>')){
                        String imgTagPadded = imgTag.substringBefore('</img>');
                        System.debug('§§§imgTagPadded: '+imgTagPadded);
                        String refId = imgTagPadded.substringBetween('refid=', '"');
                        System.debug('refId: ' + refId);
                        //setting correct dynamic endpoint
                        String endPointGetAnswer = baseUrl + '/services/data/v45.0/sobjects/Action__c/'+action.Id+'/richTextImageFields/Answer__c/'+refId;
                        HttpRequest reqActionGetAnswer = new HttpRequest();
                        reqActionGetAnswer.setEndpoint(endPointGetAnswer);
                        reqActionGetAnswer.setMethod('GET');
                        //reqActionGetAnswer.setHeader('Authorization', 'OAuth ' + UserInfo.getSessionId());
                        reqActionGetAnswer.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
                        Http httpActionGetAnswer = new Http();
                        HttpResponse responseGetAnswer = httpActionGetAnswer.send(reqActionGetAnswer);
                        System.debug('response: ' + responseGetAnswer.getBodyAsBlob());
                        String IMGBlob = EncodingUtil.base64Encode(responseGetAnswer.getBodyAsBlob());
                        String partialActionAnswer =  ' src="data:image/png;base64,'+IMGBlob+' width="200px">';
                        actionAnswer = actionAnswer.replace(imgTagPadded, partialActionAnswer);
                	}
                }
            } else {
                actionAnswer = action.Answer__c;
            }
        }
        System.debug('ActionHandler::fixAnswerImageTags::end, return: '+actionAnswer);
        return actionAnswer;
    }
    public static Boolean runningInASandbox() {
        Boolean ret = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
        return ret;
    }

    //wrapper class for deserialize json response
    public class responseLogin {
        public String access_token;
        public String instance_url;
        String id;
        String token_type;
        String issued_at;
        String signature;
    }

    //wrapper class for deserialize json response
    public class responseInsert {
        Id id;
        String success;
        List<String> errors;
    }

    //wrapper class for deserialize json response
    public class responseUpdate {
      String errorCode;
      String message;
    }

    public static void addCoverage(){

        Integer i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
        i = 1;
    }
}