/**
 * Created by mmarinelli on 13/10/2020.
 * Test Class: ClienteNonReperibileControllerTest
 */

global class ClienteNonReperibileController {
    @AuraEnabled
    global static Case getCase(Id recordId){
        return [SELECT Id,Z_NumTentativi__c,OwnerId FROM Case WHERE Id =: recordId];
    }
    @AuraEnabled
    global static Id getUserId(){
        return UserInfo.getUserId();
    }
    @AuraEnabled
    global static Casi__c getCustomSetting(){
        Casi__c casiCustomSett = Casi__c.getInstance();
        return casiCustomSett;
    }
    @AuraEnabled
    global static Decimal saveCase(Id recordId){
        Datetime dtMaxClosed = Datetime.now();
        String sms = '';
        Casi__c custSett = Casi__c.getInstance();
        Email__c emailCS = Email__c.getInstance();

        Set<String> setPriorityHigh = new Set<String>();
        Set<String> setPriorityLow = new Set<String>();

        Case case2Work = [SELECT Id,Priority,Z_MaxClosedDate__c,Z_MHPRO_Urgente__c,Z_NumTentativi__c,Z_CellulareNominativo_CC__c,
                            Z_Cell_Nominativo__c,Z_Utente_Finale_Telefono__c,Z_SMSCliNonRep__c FROM Case WHERE Id =: recordId];
        String priority = (case2Work.Priority!=null? case2Work.Priority.trim().toLowerCase() : '');

        Util.initSetFromField(setPriorityHigh, custSett.PriorityHigh__c);
        Util.initSetFromField(setPriorityLow, custSett.PriorityLow__c);

        Boolean isHigh = setPriorityHigh.contains(priority);
        Boolean isLow  = setPriorityLow.contains(priority);

        System.debug('##MIRKO::case2Work.Z_MHPRO_Urgente__c::'+case2Work.Z_MHPRO_Urgente__c);


        /** BICSWT-1015 - modificata logica
        sms = (String.isNotBlank(case2Work.Z_CellulareNominativo_CC__c)? case2Work.Z_CellulareNominativo_CC__c:
            (String.isNotBlank(case2Work.Z_Cell_Nominativo__c)? case2Work.Z_Cell_Nominativo__c:
                String.isNotBlank(case2Work.Z_Utente_Finale_Telefono__c)? case2Work.Z_Utente_Finale_Telefono__c: ''));
        **/
        sms = ( String.isNotBlank(case2Work.Z_Utente_Finale_Telefono__c) ? case2Work.Z_Utente_Finale_Telefono__c :
                (String.isNotBlank(case2Work.Z_CellulareNominativo_CC__c) ? case2Work.Z_CellulareNominativo_CC__c: '') );

        dtMaxClosed = (case2Work.Z_MHPRO_Urgente__c? dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesUrgent__c)):
                (isHigh? dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesHigh__c)):
                        (isLow? dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesLow__c)):
                                dtMaxClosed)));


        if(case2Work.Z_NumTentativi__c != null){case2Work.Z_NumTentativi__c= case2Work.Z_NumTentativi__c + 1;}
        else{case2Work.Z_NumTentativi__c= 1;}

        case2Work.Z_MaxClosedDate__c= dtMaxClosed;
        if(String.isNotBlank(sms)){
            case2Work.Z_SMSCliNonRep__c = sms.replaceAll('[^0-9]*','')+emailCs.DominioSms__c;
        }
        update case2Work;

        System.debug('##MIRKO::case2Work.Z_SMSCliNonRep__c::'+case2Work.Z_SMSCliNonRep__c);
        System.debug('Solleciti_AITest'+sms.replaceAll('[^0-9]*','')+emailCs.DominioSms__c);

        insert new CaseComment(ParentId= recordId, IsPublished=true, CommentBody='Cliente non reperibile');

        return case2Work.Z_NumTentativi__c;

    }


}