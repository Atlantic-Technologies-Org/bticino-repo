/**
*   Autore:         Andrea Borsani
*   Data creazione: 10/01/2014
*   Descrizione:    Contiene metodi di utilità generale
*
*   Classe di test: Test_Util
**/
public class Util {

    public static Boolean isSandboxOrg {
        get {
            if (isSandboxOrg == null) {
                isSandboxOrg = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
            }
            return isSandboxOrg;
        }
        set;
    }

    //Restituisce l'elenco dei campi da utilizzarsi nella query, per effettuare la clonazione
    public static string createQueryWritableFields(Map<String, Schema.SObjectField> fieldMap)
    {
        String queryString = ' ';

        List<Schema.SObjectField> fields = fieldMap.values();
        integer size = fields.size();

        boolean isFirst = true;

        for(Integer i=0;i<size;i++){

            Schema.DescribeFieldResult dfr = fields[i].getDescribe();

            if(!dfr.isCalculated() && !dfr.isAutoNumber())
                if(!isFirst)
                    queryString += ','+dfr.getName();
                else{
                    queryString += dfr.getName();
                    isFirst = false;
                }
        }

        //queryString = queryString.subString(0,queryString.length()-1);

        return queryString;
    }

    //13/01/2014:ABorsani:creato per i premessi della condivisione
    public Enum Permission{Read, Edit}

    //01/04/2014:ABorsani: restituisce un set con valori contenuti in un campo
    public static void initSetFromField(Set<String> setObj, String value){

        if(value!=null){

            String tmpString;
            for(String s: value.split(',')){

                tmpString = s.trim().toLowerCase(); //Formattazione della voce

                if(String.isNotBlank(tmpString))
                    setObj.add(tmpString);
            }
        }

    }

    //04/11/2014:ABorsani: recupero email template mediante nome sviluppatore
    public static List<EmailTemplate> getEmailTemplate(String developerName){

        return [SELECT id, Body, Subject
                FROM EmailTemplate
                WHERE developerName =:developerName];
    }

    // 20160118 R. Scarcali: recupero i Metodi di Pagamento per l'eCommerce dal Custom Setting Utility__c
    public static List<String> getMetodiPagamento_eCommerce() {
        String sMetodiP = Utility__c.getinstance().MetodiPagamento_eCommerce__c;
        system.debug('#### MetodiPagamento_eCommerce__c: ' + sMetodiP);

        list<String> lMetodiPagamento = (sMetodiP!=null?sMetodiP.split(',', 0):null);
        system.debug('#### lMetodiPagamento: ' + lMetodiPagamento);

        if (lMetodiPagamento == null) {
            lMetodiPagamento = new list<String>();
        }

        return lMetodiPagamento;

    }

    //27/04/2016:ABorsani:aggiunto metodo
    public static RecordType retrieveRecordType(String rtDevName, String sOBjType){

        return [select id,DeveloperName
                from RecordType
                where DeveloperName=:rtDevName AND
                        sobjecttype =:sOBjType];
    }

    //06/2018:EScudo:sostituzione nome ruolo per CRM-1073: nuova org vendita
    public static UserRole URoleSegKap{

        get{    if(URoleSegKap==null)
                    URoleSegKap = [Select Id, Name
                                    from UserRole
                                    where Name =: cost.RUOLO_SEG_PR]; //'SEG-KAP'

                return URoleSegKap;
            }

        set;
    }

    // 20180827 - ftrapani recupero tutti i sub role
    public static Set<ID> getAllSubRoleIds(Set<ID> roleIds) {
        System.debug('START getAllSubRoleIds');
        Set<ID> currentRoleIds = new Set<ID>();

        // recupero i subRole di primo livello
        for(UserRole userRole :[select Id from UserRole where ParentRoleId IN :roleIds AND ParentRoleID != null]) {
          currentRoleIds.add(userRole.Id);
        }

        // recupero eventuali subRole di subRole
        if(currentRoleIds.size() > 0) {
          //currentRoleIds.addAll(getAllSubRoleIds(currentRoleIds));
        }

        return currentRoleIds;
    }

    // 20180827 - ftrapani recupero tutti i parent role
    public static Set<ID> getParentRoleId(Set<ID> roleIds) {
        System.debug('START getParentRoleId');
        Set<ID> currentRoleIds = new Set<ID>();
        // recupero i parent diretti
        for(UserRole ur :[select Id, ParentRoleId from UserRole where Id IN: roleIds]) {
          currentRoleIds.add(ur.ParentRoleId);
        }

        // recupero eventuali parent dei parent
        if(currentRoleIds.size() > 0) {
            //currentRoleIds.addAll(getParentRoleId(currentRoleIds));
        }

        return currentRoleIds;
    }

    //ftrapani - 20181013 - metodo per determinare se siamo in sandbox
    public Static Boolean isSandbox(){

        String host = URL.getSalesforceBaseUrl().getHost();
        String server = host.substring(0,host.indexOf('.'));

        // It's easiest to check for 'my domain' sandboxes first
        // even though that will be rare
        if(server.contains('--'))
            return true;

        // tapp0 is a unique "non-cs" server so we check it now
        if(server == 'tapp0')
            return true;

        // If server is 'cs' followed by a number it's a sandbox
        if(server.length()>2){
            if(server.substring(0,2)=='cs'){
                try{
                    Integer.valueOf(server.substring(2,server.length()));
                }
                catch(exception e){
                    //started with cs, but not followed by a number
                    return false;
                }

                //cs followed by a number, that's a hit
                return true;
            }
        }

        // If we made it here it's a production box
        return false;
    }
    
    public static Map<String,String> getMapFromCost(){
        List<Cost__c> mcs = Cost__c.getall().values();
        Map<String,String> mapsValue = new Map<String,String>();
        
        for(Cost__c myCost : mcs){
            mapsValue.put(myCost.Name,myCost.CostValue__c);
            
        }
        return mapsValue;
    }



    public static PermissionReport HasCreatePermission(String sObjectName, Id userId) {
        PermissionReport r = new PermissionReport();
        List<PermissionSetAssignment> psas =
        [SELECT Assignee.Name, PermissionSet.Id, PermissionSet.isOwnedByProfile, PermissionSet.Profile.Name, PermissionSet.Label
        FROM PermissionSetAssignment WHERE PermissionSetId IN
        (SELECT ParentId FROM ObjectPermissions WHERE SObjectType = :sObjectName AND PermissionsCreate = true)
        AND Assignee.Id = :userId];
        r.HasPermission = psas.size() > 0;
        if (r.HasPermission) {
            PermissionSetAssignment psa = psas[0];
            r.IsProfile = psa.PermissionSet.isOwnedByProfile;
            r.Label = r.IsProfile ? psa.PermissionSet.Profile.Name : psa.PermissionSet.Label;
        }
        return r;
    }

    public class PermissionReport {
        public boolean HasPermission {get; set;}  // true if have permission via profile or permission set
        public boolean IsProfile {get; set;}  // true if profile, false if permission set
        public String Label {get; set;}  // the name of the profile or permission set granting access
    }
}