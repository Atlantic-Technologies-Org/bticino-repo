@RestResource(urlMapping='/Preventivo/v1/*')
global class RestPreventivoService {

    @HttpPost
    global static void doPost() {
        RestRequest request = RestContext.request;
        String jSONRequestBody = request.requestBody.toString().trim();
        RestContext.response.addHeader('Content-Type', 'application/json');
    //system.debug('###MIRKOSIMONE::JSON::'+jSONRequestBody);
        try{
            RestPreventivoRequestWrapper  preventivoSistemaWrapper = (RestPreventivoRequestWrapper)JSON.deserializeStrict(jSONRequestBody,RestPreventivoRequestWrapper.class);
            RestPreventivoResponseWrapper preventivoResponseWrapper = RestPreventivoServiceUtils.Validator(preventivoSistemaWrapper);
            if ( preventivoResponseWrapper.status == 'KO' ){RestContext.response.responseBody = Blob.valueOf( JSON.serialize(preventivoResponseWrapper) );}
            if ( preventivoResponseWrapper.status == 'OK' ){
                preventivoResponseWrapper = RestPreventivoServiceUtils.processRequest(preventivoSistemaWrapper);
            }

            if ( RestPreventivoServiceUtils.currentPreventivo != null ){
                preventivoResponseWrapper.preventivoId = RestPreventivoServiceUtils.currentPreventivo.Id;
                if(string.isNotBlank(RestPreventivoServiceUtils.currentPreventivo.Id)){
                    Z_Offerta__c newPrev = [SELECT Id,Z_NomeUnivoco__c,CreaNegoziazione__c,NegoziazioneAutomatica__c,Z_Stato__c FROM Z_Offerta__c WHERE Id =: RestPreventivoServiceUtils.currentPreventivo.Id];
                    if(string.isNotBlank(newPrev.Z_NomeUnivoco__c)){
                        preventivoResponseWrapper.codicePreventivo = newPrev.Z_NomeUnivoco__c;
                    }
                    if(preventivoSistemaWrapper.creaNegoziazione != null){
                        newPrev.CreaNegoziazione__c= preventivoSistemaWrapper.creaNegoziazione;
                        newPrev.NegoziazioneAutomatica__c= preventivoSistemaWrapper.creaNegoziazione;
                        update newPrev;
                    }
                }

                System.debug('LATRAP azione ' + preventivoSistemaWrapper.azione);
                List<Z_Gruppo_Offerta__c> listGruppi = [SELECT Id, Name FROM Z_Gruppo_Offerta__c WHERE Z_Offerta__c=:RestPreventivoServiceUtils.currentPreventivo.Id];
                List<Z_Gruppo_Offerta__c> listGruppi2Delete = new List<Z_Gruppo_Offerta__c>();
                if(String.isBlank(preventivoSistemaWrapper.azione)){
                    Map<Id,Decimal> mapGruppiConRighe = new Map<Id,Decimal>();
                    List<AggregateResult> listGruppiConRighe = [SELECT count(Id) tot, Z_GruppOfferta__c idGruppo FROM Z_RigaOfferta__c WHERE Z_Offerta__c=:RestPreventivoServiceUtils.currentPreventivo.Id GROUP BY Z_GruppOfferta__c];

                    Set<Id> group2Delete =  new Set<Id>();

                    for(AggregateResult myAgg : listGruppiConRighe){
                        mapGruppiConRighe.put((String) myAgg.get('idGruppo'),(Decimal) myAgg.get('tot'));
                    }
                    for(Z_Gruppo_Offerta__c myGruppo : listGruppi){
                        if(!mapGruppiConRighe.containsKey(myGruppo.Id)){group2Delete.add(myGruppo.Id);}
                    }

                    if(!group2Delete.isEmpty()){
                        listGruppi2Delete = [SELECT Id FROM Z_Gruppo_Offerta__c WHERE Id IN:group2Delete];
                    }

                } else {
                    /*for (RestPreventivoRequestWrapper.GruppoOfferta gruppoOfferta: preventivoSistemaWrapper.gruppiOfferta ){
                        if(gruppoOfferta.azioneGruppo=='S'){
                            for(Z_Gruppo_Offerta__c gruppoReal : listGruppi){
                                if(gruppoReal.Name==gruppoOfferta.nomeGruppoOfferta){
                                    listGruppi2Delete.add(gruppoReal);
                                }
                            }
                        }

                    }*/
                }

                if(!listGruppi2Delete.isEmpty()){delete listGruppi2Delete;}



                RestContext.response.responseBody = Blob.valueOf( JSON.serialize(preventivoResponseWrapper) );
            }
        }
        catch(Exception e){
            String errorMesage = 'Cause: ' + e.getCause() + '\n'+ 'Line number: ' + e.getLineNumber() + '\n'+ 'Message: ' + e.getMessage() + '\n'+ 'Exception type: ' + e.getTypeName() + '\n'+ '----- Stack Trace -----\n' +e.getStackTraceString();RestPreventivoResponseWrapper preventivoResponseWrapper = new RestPreventivoResponseWrapper('KO', '500', errorMesage);if ( RestPreventivoServiceUtils.currentPreventivo != null ){preventivoResponseWrapper.preventivoId = RestPreventivoServiceUtils.currentPreventivo.Id;Z_Offerta__c newPrev = [SELECT Id,Z_NomeUnivoco__c FROM Z_Offerta__c WHERE Id =: RestPreventivoServiceUtils.currentPreventivo.Id];if(string.isNotBlank(newPrev.Z_NomeUnivoco__c)){preventivoResponseWrapper.codicePreventivo = newPrev.Z_NomeUnivoco__c;}}RestContext.response.responseBody = Blob.valueOf( JSON.serialize(preventivoResponseWrapper) );
        }

    }
}