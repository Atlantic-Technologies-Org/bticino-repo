/**
 * Created by avarvaro on 12-Oct-20.
 * Test CLass: TODO: DA CREARE!
 */
public with sharing class ErogaTrattativeDaCliente_ApexCtrl {

    //Utility Attributes
    private static final String REPORT_DEV_NAME = 'Raggruppamento_Trattative_Lco';
    private static final String FASE_TRATTATIVA_APPROVATA = '05';
    private static final String GG_ACC_MACROCATEGORY = 'GG';
    private static final String REC_MODE_MO = 'MR01';
    private static final String REC_MODE_NC = 'MR02';
    private static final String REC_MODE_EXTRASCONTO = 'MR04';
    private static final List<PicklistEntry> TRAT_TYPE_ENTRIES = Schema.SObjectType.Trattativa__c.fields.Tipo_Trattativa__c.getPicklistValues();
    private static final List<PicklistEntry> RECUPERO_MODE_ENTRIES = Schema.SObjectType.Trattativa__c.fields.Modalita_Recupero__c.getPicklistValues();

    /**
     * Retrieves All Fields Labels used in component markup
     * @return a map with all Fields Label needed
     */
    @AuraEnabled
    public static Map<String, String> getFieldLabels() {
        Map<String, String> labelsMap = new Map<String, String>();

        //Trattativa Labelscumulanotacredito
        labelsMap.put('Tr_Code', Schema.SObjectType.Trattativa__c.fields.CodiceTrattativaOpportunita__c.label);
        labelsMap.put('Tr_Name', Schema.SObjectType.Trattativa__c.fields.Descrizione__c.label);
        labelsMap.put('Tr_Type', Schema.SObjectType.Trattativa__c.fields.Tipo_Trattativa__c.label);
        labelsMap.put('Tr_RecuperoMode', Schema.SObjectType.Trattativa__c.fields.Modalita_Recupero__c.label);
        labelsMap.put('Tr_DaCumulare', Schema.SObjectType.Trattativa__c.fields.Da_cumulare__c.label);
        labelsMap.put('Tr_RagSoc', Schema.SObjectType.Trattativa__c.fields.Cliente__c.label);
        labelsMap.put('Tr_GGPuntoVendita', Schema.SObjectType.Trattativa__c.fields.GG_Punto_Vendita__c.label);
        labelsMap.put('Tr_SedeInvio', Schema.SObjectType.Trattativa__c.fields.Sede_Invio_MO_NC__c.label);
        labelsMap.put('Tr_SedeErogaz', Schema.SObjectType.Trattativa__c.fields.SedeInvio_Full__c.label);

        //TrattativaGroup Labels 
        labelsMap.put('TG_GroupInfo', Label.TrattativaGroupInfo);
        labelsMap.put('TG_TargetFatturatoSum', Label.TargetFatturatoSum);
        labelsMap.put('TG_RecuperoStimatoSum', Label.RecuperoStimatoSum);
        labelsMap.put('TG_ImportoMoDispoSum', Label.ImportoMoDispoSum);
        labelsMap.put('TG_TrattativeGrouped', Label.TrattativeGrouped);

        return labelsMap;
    }

    /**
     * Retrieves the Default set of Filters to apply on the initial Trattative's query
     * @return the serialized object containing the set of Default Filters
     */
   /* @AuraEnabled BICSWITCHON
    public static String getDefaultFilters(String accId) {
        List<Account> accList = [SELECT Id, Name, Z_MacroCat__c FROM Account WHERE Id = :accId];
        if (accList.isEmpty()) {
            throw new AuraHandledException(Label.Error_ErrorRetrievingAccount);
        }
        return JSON.serialize(new SearchFiltersWrapper(accList[0].Z_MacroCat__c.equals(GG_ACC_MACROCATEGORY)));
    }*/

    /**
     * Retrieves the Report to show if a "Da_Cumulare = false" TrattativaGroup is selected
     * @return the Report Url to be redirected to
     */
    @AuraEnabled
    public static String getBaseReportUrl() {
        List<Report> reportList = [SELECT Id, Name, DeveloperName FROM Report WHERE DeveloperName = :REPORT_DEV_NAME];
        if (reportList.isEmpty()) {
            throw new AuraHandledException(Label.Error_ErrorRetrievingReport);
        }
        return System.Url.getOrgDomainUrl().toExternalForm() + '/lightning/r/Report/' + reportList[0].Id;
    }

    @AuraEnabled
    public static String getFilteredTrattative(String accId /*, String serFilters BICSWITCHON*/) {
        List<TrattativaGroup> groupList = new List<TrattativaGroup>();
        try {
            //Getting Query Filters
            /*System.debug('##### ErogaTrattativeDaCliente_ApexCtrl - getFilteredTrattative - input Filters:\n' + serFilters);
            SearchFiltersWrapper filtersObj = (SearchFiltersWrapper) JSON.deserialize(serFilters, SearchFiltersWrapper.class);*/

            //Retrieving Filtered Trattative
            String queryString = 'SELECT Id, Name, CodiceTrattativaOpportunita__c, Descrizione__c, Tipo_Trattativa__c, Modalita_Recupero__c, Da_cumulare__c,Periodo_Al__c, ' +
                    'Sede_Invio_MO_NC__c, Sede_Invio_MO_NC__r.Name, SedeInvio_Full__c, Cliente__c, RagioneSociale_Full__c, GG_Punto_Vendita__c, PuntoVendita_Full__c, ' +
                    'Fatturato_Target__c, Recupero_Stimato__c, Imp_MO_disp__c, Data_Approvazione__c, OwnerId, Owner.Name, Periodo_Dal__c,Sede_Invio_MO_NC__r.Z_IDCliente__c, Sede_Invio_MO_NC__r.BillingStreet, ' +
                    'Sede_Invio_MO_NC__r.BillingPostalCode, Sede_Invio_MO_NC__r.BillingCity, Sede_Invio_MO_NC__r.BillingState FROM Trattativa__c ' +
                    'WHERE Fase__c = :FASE_TRATTATIVA_APPROVATA AND Erogazione_Terminata__c = false AND Sede_Invio_MO_NC__c != null AND Sede_Invio_MO_NC__c = :accId' /*+ getTrattativeConditions(filtersObj, accId) BICSWITCHON*/ +
                    ' ORDER BY Da_cumulare__c DESC, Tipo_Trattativa__c ASC, Modalita_Recupero__c ASC, Sede_Invio_MO_NC__c ASC';
            List<Trattativa__c> trattativeList = Database.query(queryString);

            //Grouping Trattive in Wrapper List to send to the client
            groupList = groupTrattativeList(trattativeList);
        } catch (Exception e) {
            System.debug('*****ErogaTrattativeDaCliente_ApexCtrl - getFilteredTrattative - Exception Message:\n' + e.getMessage() + '\nStackTrace:\n' + e.getStackTraceString());
            String msg2Show = Label.ErrorWhileGroupingTrattative + ': ' + e.getMessage();
            throw new AuraHandledException(msg2Show);
        }
        return JSON.serialize(groupList);
    }

    /*@TestVisible BICSWITCHON
    private static String getTrattativeConditions(SearchFiltersWrapper filtersObj, String accId) {
        String conditions = '';
        if (filtersObj.isRagSociale) {
            conditions += getCondSeparator(conditions) + 'Cliente__c = \'' + accId + '\'';
        }
        if (filtersObj.isGgPuntoVendita) {
            conditions += getCondSeparator(conditions) + 'GG_Punto_Vendita__c = \'' + accId + '\'';
        }
        if (filtersObj.isSedeInvio) {
            conditions += getCondSeparator(conditions) + 'Sede_Invio_MO_NC__c = \'' + accId + '\'';
        }
        return String.isNotBlank(conditions) ? ' AND (' + conditions + ')' : '';
    }*/

    /*@TestVisible
    private static String getCondSeparator(String cond) {
        return String.isNotBlank(cond) ? ' OR ' : '';
    }*/

    @TestVisible
    private static List<TrattativaGroup> groupTrattativeList(List<Trattativa__c> trattativeList) {
        Map<String, TrattativaGroup> groupMap = new Map<String, TrattativaGroup>();
        for (Trattativa__c currTrattativa : trattativeList) {
            if (isValidTrattativa(currTrattativa)) {
                if(!currTrattativa.Da_cumulare__c ||
                        (currTrattativa.Da_cumulare__c && currTrattativa.Periodo_Al__c < System.today()  && currTrattativa.Tipo_Trattativa__c!='02' && currTrattativa.Tipo_Trattativa__c!='05') ||
                        (currTrattativa.Da_cumulare__c && (currTrattativa.Tipo_Trattativa__c=='02' || currTrattativa.Tipo_Trattativa__c=='05'))
                   ){//BICSWITCHON
                    String currGroupKey = getGroupKeyFromTrattativa(currTrattativa);
                    if (groupMap.containsKey(currGroupKey)) {
                        groupMap.get(currGroupKey).addTrattativa(currTrattativa);
                    } else {
                        groupMap.put(currGroupKey, new TrattativaGroup(currTrattativa));
                    }
                }

            }
        }
        return groupMap.values();
    }

    @TestVisible
    private static Boolean isValidTrattativa(Trattativa__c currRecord) {
        return ((currRecord.Modalita_Recupero__c=='MR01' && currRecord.Imp_MO_disp__c>0) || (currRecord.Modalita_Recupero__c != REC_MODE_EXTRASCONTO && currRecord.Modalita_Recupero__c!='MR01') || (currRecord.Modalita_Recupero__c == REC_MODE_EXTRASCONTO && currRecord.Periodo_Dal__c.year() <= System.today().year()));
    }

    @TestVisible
    private static String getGroupKeyFromTrattativa(Trattativa__c currRecord) {
        return String.valueOf(currRecord.Da_cumulare__c) + '-' + currRecord.Tipo_Trattativa__c + '-' + currRecord.Modalita_Recupero__c + '-' + currRecord.Sede_Invio_MO_NC__c;
    }

    @AuraEnabled
    public static String goToAsIsApex(String serTrattativaObj, String accId ) {
        System.debug('##### ErogaTrattativeDaCliente_ApexCtrl - goToAsIsApex - Serialized TrattativaGroup:\n' + serTrattativaObj);
        TrattativaGroup groupRecord = (TrattativaGroup) JSON.deserialize(serTrattativaObj, TrattativaGroup.class);
        System.debug('##### ErogaTrattativeDaCliente_ApexCtrl - goToAsIsApex - Deserialized TrattativaGroup:\n' + groupRecord);

        String erogaResult;
        if (groupRecord.recuperoModeValue == REC_MODE_MO) {
            erogaResult = BS_Trattative_Eroga_MO.erogaMO(groupRecord.trattativaId) + '?idTrattativa=' + groupRecord.trattativaId+'&all=true&idCliente='+accId;//BICSWITCHON aggiunti all e idCliente
        } else if (groupRecord.recuperoModeValue == REC_MODE_NC) {
            erogaResult = BS_Trattative_Eroga_NC.erogaNC(groupRecord.trattativaId) + '?idTrattativa=' + groupRecord.trattativaId+'&all=true&idCliente='+accId;//BICSWITCHON aggiunti all e idCliente
        } else if (groupRecord.recuperoModeValue == REC_MODE_EXTRASCONTO) {
            erogaResult = erogaExtraSconto(groupRecord.trattativaId) + '?id=' + groupRecord.trattativaId+'&all=true&idCliente='+accId;//BICSWITCHON aggiunti all e idCliente
        } else {
            throw new AuraHandledException(Label.Error_IncorrectTrattaivaType);
        }
        return erogaResult;
    }

    @TestVisible
    private static String erogaExtraSconto(String trattativaId) {
        //Retrieving the current Trattativa from input Id
        List<Trattativa__c> currTrattList = [SELECT Id, Name, Tipo_Trattativa__c, Fase__c, Modalita_Recupero__c, Cliente__c, Cliente__r.Z_IDCliente__c, Motivo_Spesa__c, Sede_Invio_MO_NC__c,
                                                    GG_Punto_Vendita__r.Name, OwnerId, Erogazione_Terminata__c, Periodo_Al__c, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Z_IDCliente__c,
                                                    Sede_Invio_MO_NC__r.Name, Sede_Invio_MO_NC__r.Z_IDCliente__c, Periodo_Dal__c, Descrizione__c, Da_cumulare__c, CodiceCumulo__c, Area_Competenza__c
                                            FROM Trattativa__c WHERE Id = :trattativaId];
        if (currTrattList.isEmpty()) {
            throw new AuraHandledException(Label.ErrorWhileGroupingTrattative);
        }
        Trattativa__c currTratt = currTrattList[0];

        //Checking Tipo Trattativa
        if (currTratt.Tipo_Trattativa__c != Cost.NEGOZIAZIONE_06) {
            throw new AuraHandledException(Label.Error_IncorrectTrattaivaType);
        }

        //Checking "CheckProfile"
        String profileError = ControlloAbilitazioneProfili.checkProfile(currTratt.Id);
        if (String.isNotBlank(profileError)) {
            throw new AuraHandledException(profileError);
        }

        PageReference pageRef = Page.ErogaExtrasconto;
        return 'URL:' + pageRef.getUrl();
    }

    @TestVisible
    private static String getSedeInvioInfo(Trattativa__c currTrattativa) {
        return currTrattativa.Sede_Invio_MO_NC__r.Name + ' - ' + currTrattativa.Sede_Invio_MO_NC__r.BillingStreet + ', ' +
                currTrattativa.Sede_Invio_MO_NC__r.BillingPostalCode + ', ' + currTrattativa.Sede_Invio_MO_NC__r.BillingCity + ', ' + currTrattativa.Sede_Invio_MO_NC__r.BillingState;
    }

   /*
   public class SearchFiltersWrapper {
        public Boolean isRagSociale;
        public Boolean isGgPuntoVendita;
        public Boolean isSedeInvio;
        public Boolean isGG;

        //Constructor for the Default set of Filters based on isGG value
        public SearchFiltersWrapper(Boolean isGGValue) {
            this.isRagSociale = true;
            this.isSedeInvio = false;
            this.isGG = isGGValue;
            this.isGgPuntoVendita = isGGValue;
        }
    }*/

    public class TrattativaGroup {

        //Attributes
        public String groupKey;
        public Boolean isSelected;
        public Integer recordCount;
        public String trattativaId;
        public Boolean isDaCumulare;
        public String trattativaTypeValue;
        public String trattativaTypeLabel;
        public String recuperoModeValue;
        public String recuperoModeLabel;
        public String sedeErogazId;
        public String sedeErogazName;
        public String codiceCliente;//BICSWITCHON
        public String sedeErogazLink;
        public Decimal targetFatturatoSum;
        public Decimal recuperoStimatoSum;
        public Decimal importoMoDispoSum;

        //Constructor
        public TrattativaGroup(Trattativa__c currTrattativa) {
            this.groupKey = getGroupKeyFromTrattativa(currTrattativa);
            this.isSelected = false;
            this.recordCount = 1;
            this.trattativaId = currTrattativa.Id;
            this.isDaCumulare = currTrattativa.Da_cumulare__c;
            this.trattativaTypeValue = currTrattativa.Tipo_Trattativa__c;
            this.recuperoModeValue = currTrattativa.Modalita_Recupero__c;
            this.sedeErogazId = currTrattativa.Sede_Invio_MO_NC__c;
            this.sedeErogazName = currTrattativa.Sede_Invio_MO_NC__r.Name;
            this.codiceCliente = currTrattativa.Sede_Invio_MO_NC__r.Z_IDCliente__c;//BICSWITCHON
            this.sedeErogazLink = getSedeInvioInfo(currTrattativa);
            this.targetFatturatoSum = currTrattativa.Fatturato_Target__c;
            this.recuperoStimatoSum = currTrattativa.Recupero_Stimato__c;
            this.importoMoDispoSum = currTrattativa.Imp_MO_disp__c;

            //Retrieving Picklist Label Values
            for (PicklistEntry currEntry : TRAT_TYPE_ENTRIES) {
                if (currEntry.getValue() == currTrattativa.Tipo_Trattativa__c) {
                    this.trattativaTypeLabel = currEntry.getLabel();
                }
            }
            for (PicklistEntry currEntry : RECUPERO_MODE_ENTRIES) {
                if (currEntry.getValue() == currTrattativa.Modalita_Recupero__c) {
                    this.recuperoModeLabel = currEntry.getLabel();
                }
            }
        }

        public void addTrattativa(Trattativa__c currTrattativa) {
            this.recordCount++;
            this.targetFatturatoSum += currTrattativa.Fatturato_Target__c;
            this.recuperoStimatoSum += currTrattativa.Recupero_Stimato__c;
            this.importoMoDispoSum += currTrattativa.Imp_MO_disp__c;
        }

    }

}