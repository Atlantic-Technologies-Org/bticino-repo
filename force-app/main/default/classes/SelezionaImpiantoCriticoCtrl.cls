public class SelezionaImpiantoCriticoCtrl {

    public static final String CLASS_NAME = SelezionaImpiantoCriticoCtrl.class.getName();

    public Id moduloInterventoId { get; set; }
    public List<Z_ImpCritico__c> listImpiantiCritici {get; set;}
    public String searchNome {get; set;}
    public String selectedValue {get; set;}
    public Z_Intervento__c moduloIntervento { get; set; }
    private ApexPages.StandardController stdCtrl;

    public SelezionaImpiantoCriticoCtrl(ApexPages.StandardController stdCtrl){
        moduloInterventoId = stdCtrl.getId();
        this.stdCtrl = stdCtrl;
    }

    public void search() {
        if (searchNome == '') {
            SystemMessage.messageWarning('Specificare un valore');
        } else {
            String tmp = searchNome;
            searchNome = '%' + searchNome + '%';
            listImpiantiCritici = [
                    SELECT Id,Name
                            FROM Z_ImpCritico__c
                            WHERE RecordType.DeveloperName = 'Z_ImpCri'
                                    AND Name LIKE :searchNome
            ];

            System.debug('### ' + CLASS_NAME + ' - IMPIANTI CRITICI: ' + listImpiantiCritici);
            searchNome = tmp;
            if (listImpiantiCritici.isEmpty()) {
                SystemMessage.messageWarning('L\'impianto critico [' + searchNome + '] non risulta disponibile');
            }
        }
    }

    public PageReference substituteImpCrit(){
        System.debug('### ' + CLASS_NAME + ' - SELEZIONATO: ' + selectedValue);
        PageReference pg = null;
        try{
            if(selectedValue!=null){
                moduloIntervento = [SELECT Id, Z_Impianto_critico__c FROM Z_Intervento__c WHERE Id = :moduloInterventoId LIMIT 1];
                moduloIntervento.Z_Impianto_critico__c = selectedValue;
                System.debug('### ' + CLASS_NAME + ' - MODULO INTERVENTO: ' + moduloIntervento);
                update moduloIntervento;
            }
            pg = this.stdCtrl.cancel();
        } catch (Exception e){
            SystemMessage.messageError('Save Failed');
        }

        return pg;
    }

}