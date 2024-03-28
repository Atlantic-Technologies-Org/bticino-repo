/**
 * Created by avarvaro on 26-Feb-20.
 * Test Class: Test_NewAccordoPannelloCartello
 */
public with sharing class NewAccordoPannelloCartello_ApexCtrl {

    //Default Attributes and Constants
    private static final String DEF_COUNTRY = 'IT';
    private static final String DEF_VERSION = 'Standard';
    private static final String DEF_NEW_STATUS = 'Nuova';
    private static final String PANNELLO_RT_ID = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get('Accordo_Pannello').getRecordTypeId();
    private static final String CARTELLO_RT_ID = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get('Accordo_Cartello').getRecordTypeId();
    private static final List<String> AVAILABLE_RTs = new List<String>{'Accordo_Cartello', 'Accordo_Pannello'};
    private static final String COORDINATOR_ROLE = 'COO_RE';
    private static final String DEF_PRIO = 'Media';

    //Wrapper Class used to set starting Default Fields on new Richiesta Allestimento Object
    public class DefaultFieldsObject {
        public String ownerId;
        public String ownerName;
        public String projectId;
        public String projectName;
        public String accordoImmobId;
        public String accordoImmobName;
        public String accountId;
        public String accountName;
        public String rtPannello;
        public String rtCartello;
        public String nazioneSpediz;
        public String version;
        public String status;
        public String priorita;

        public DefaultFieldsObject(Z_Progetto__c projObj) {
            this.ownerId = projObj.OwnerId;
            this.ownerName = projObj.Owner.Name;
            this.projectId = projObj.Id;
            this.projectName = projObj.Name;
            if (!projObj.AccordiMHR__r.isEmpty()) {
                this.accordoImmobId = projObj.AccordiMHR__r[0].Id;
                this.accordoImmobName = projObj.AccordiMHR__r[0].Name;
                this.accountId = projObj.AccordiMHR__r[0].Z_Account__c;
                this.accountName = projObj.AccordiMHR__r[0].Z_Account__r.Name;
            }
            this.rtPannello = PANNELLO_RT_ID;
            this.rtCartello = CARTELLO_RT_ID;
            this.nazioneSpediz = DEF_COUNTRY;
            this.version = DEF_VERSION;
            this.status = DEF_NEW_STATUS;
            this.priorita = DEF_PRIO;

            if (String.isBlank(this.ownerId) || String.isBlank(this.projectId) || String.isBlank(this.accordoImmobId) || String.isBlank(this.accountId)) {
                throw new AuraHandledException(Label.Error_ProjectWithMissingInfo);
            }
        }
    }

    //Wrapper Class used for Custom Picklist Values
    public class PickListValuesWrap {
        public String value;
        public String label;

        public PickListValuesWrap(String inputValue, String inputLabel) {
            this.value = inputValue;
            this.label = inputLabel;
        }
    }

    /**
     * Action Allowed only if:
     *  - Current User has Edit permission on the Project
     *  - Current User is a System Admin
     *  - The Project is linked to an "Accordo Immobilare" with a Customer
     *
     * @param projectId is the Id of the Current Project
     * @return a serialized version of the DefaultFieldsObject wrapper, that contains all Default values of the
     * new Richiesta Allestimento record
     */
    @AuraEnabled
    public static String isActionAllowed(String projectId) {
        List<Z_Progetto__c> projList = [SELECT  Id, Name, OwnerId, Owner.Name, (SELECT Id, Name, Z_Account__c, Z_Account__r.Name, CreatedDate FROM AccordiMHR__r WHERE Z_Stato__c IN ('Acquisito','Bozza') Order by createdDate limit 1 )
                                        FROM Z_Progetto__c WHERE Id = :projectId];
        //Preliminary Checks
        if (projList.isEmpty()) {
            throw new AuraHandledException(Label.ErrorRetrievingProject);
        }
        if (!UserInfo.getProfileId().startsWith(Cost.PROFILE_ADMIN) && !userHasEditAccessOnProject(projList[0].Id)) {
            throw new AuraHandledException(Label.RichiestaDispositivoNotAllowedCurrentUser);
        }
        if (projList[0].AccordiMHR__r.isEmpty()) {
            throw new AuraHandledException(Label.ErrorProjectWithoutAccordoImmobiliare);
        }

        //Building DefaultObject
        DefaultFieldsObject defaultObj = new DefaultFieldsObject(projList[0]);
        System.debug('##### NewAccordoPannelloCartello_ApexCtrl - isActionAllowed - DefaultObject:\n' + defaultObj);
        return JSON.serialize(defaultObj);
    }

    private static Boolean userHasEditAccessOnProject(String projId) {
        List<UserRecordAccess> permissionsList = [  SELECT RecordId, HasEditAccess FROM UserRecordAccess
        WHERE UserId = :UserInfo.getUserId() AND RecordId = :projId ];
        return (!permissionsList.isEmpty() && permissionsList[0].HasEditAccess);
    }

    /**
     * Retrieves All Fields Labels used in "NewAccordoPannelloCartello" component forms and re
     *
     * @return a map with all Fields Label needed
     */
    @AuraEnabled
    public static Map<String, String> getFieldLabels() {
        Map<String, String> labelsMap = new Map<String, String>();

        //Richiesta Allestimento Field Labels
        labelsMap.put('RA_Progetto', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Progetto__c.label);
        labelsMap.put('RA_AccordoImmob', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Accordo_Immobiliare__c.label);
        labelsMap.put('RA_Cliente', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Z_Account__c.label);
        labelsMap.put('RA_Indirizzo', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Indirizzo__c.label);
        labelsMap.put('RA_City', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Citta__c.label);
        labelsMap.put('RA_CAP', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.CAP__c.label);
        labelsMap.put('RA_Nazione', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Nazione__c.label);
        labelsMap.put('RA_Provincia', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Provincia__c.label);
        labelsMap.put('RA_Cell', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Cellulare__c.label);
        labelsMap.put('RA_Email', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Email__c.label);
        labelsMap.put('RA_OrariCantiere', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Orari_Cantiere__c.label);
        labelsMap.put('RA_Note', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Note__c.label);
        labelsMap.put('RA_Linea', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Linea__c.label);
        labelsMap.put('RA_Realizzazione', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Realizzazione__c.label);
        labelsMap.put('RA_Versione', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Versione__c.label);
        labelsMap.put('RA_Priorita', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Priorita__c.label);
        labelsMap.put('RA_DataConsegnaReq', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Data_Consegna_Richiesta__c.label);
        labelsMap.put('RA_Logo', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Logo__c.label);
        labelsMap.put('RA_ClienteInformatoSuTasse', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Cliente_Informato_di_Tasse_a_Suo_Carico__c.label);
        labelsMap.put('RA_SerieCivile', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Serie_Civile__c.label);
        labelsMap.put('RA_ColoreFrutti', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Colore_Frutti__c.label);
        labelsMap.put('RA_ColorePlacca', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Colore_Placca__c.label);
        labelsMap.put('RA_TipoComandi', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Tipo_Comandi__c.label);
        labelsMap.put('RA_FunzEliminare', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Funzioni_da_Eliminare__c.label);
        labelsMap.put('RA_FunzAggiungere', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Funzioni_da_Aggiungere__c.label);
        labelsMap.put('RA_Altezza', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Altezza__c.label);
        labelsMap.put('RA_Lunghezza', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Lunghezza__c.label);
        labelsMap.put('RA_Profondita', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Profondita__c.label);
        labelsMap.put('RA_NoteRealizzaz', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Note_di_Realizzazione__c.label);
        labelsMap.put('RA_ConnessioneWeb', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Connessione_Web__c.label);
        labelsMap.put('RA_Presso', Schema.SObjectType.Z_RichiestaAllestimento__c.fields.Presso__c.label);

        return labelsMap;
    }

    @AuraEnabled
    public static String getAvailablesRecordTypes() {
        List<PickListValuesWrap> valuesList = new List<PickListValuesWrap>();
        List<RecordTypeInfo> recTypesInfoList = Schema.Z_RichiestaAllestimento__c.SObjectType.getDescribe().getRecordTypeInfos();
        for (RecordTypeInfo currInfo : recTypesInfoList) {
            if (currInfo.isActive() && currInfo.isAvailable() && !currInfo.isMaster() && AVAILABLE_RTs.contains(currInfo.getDeveloperName())) {
                valuesList.add(new PickListValuesWrap(currInfo.getRecordTypeId(), currInfo.getName()));
            }
        }
        System.debug('##### NewAccordoPannelloCartello_ApexCtrl - getAvailablesRecordTypes - Available RTs:\n' + valuesList);
        return JSON.serialize(valuesList);
    }

    @AuraEnabled
    public static String saveNewAccordo(String serializedAccordo) {
        String newAccordoId;
        Savepoint sPoint = Database.setSavepoint();
        try {
            //Deserializing the Input
            System.debug('*****NewAccordoPannelloCartello_ApexCtrl - saveNewAccordo - Serialized Accordo:\n' + serializedAccordo);
            Z_RichiestaAllestimento__c newRequest = (Z_RichiestaAllestimento__c) JSON.deserialize(serializedAccordo, Z_RichiestaAllestimento__c.class);
            System.debug('*****NewAccordoPannelloCartello_ApexCtrl - saveNewAccordo - Deserialized Accordo:\n' + newRequest);

            //Fill the Coordinatore RE Field as the Approver
            newRequest.Coordinatore_RE__c = getCoordinatorUserId();

            //Insert the new Request
            insert newRequest;
            newAccordoId = newRequest.Id;

        } catch (Exception e) {
            System.debug('*****NewAccordoPannelloCartello_ApexCtrl - saveNewAccordo - Exception Message:\n' + e.getMessage() + '\nStackTrace:\n' + e.getStackTraceString());
            Database.rollback(sPoint);
            String msg2Show = Label.ErrorWhileCreatingNewAccordoDispositivo + ': ' + e.getMessage();
            throw new AuraHandledException(msg2Show);
        }
        return newAccordoId;
    }

    private static String getCoordinatorUserId() {
        List<User> coordinatorList = [SELECT Id, Name FROM User WHERE UserRole.DeveloperName = :COORDINATOR_ROLE];
        if (coordinatorList.isEmpty()) {
            throw new AuraHandledException(Label.Error_CoordinatorNotFound);
        }
        return coordinatorList[0].Id;
    }

}