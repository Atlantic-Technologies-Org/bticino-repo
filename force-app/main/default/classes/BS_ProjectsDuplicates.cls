public class BS_ProjectsDuplicates{

    @AuraEnabled
    public static List<projectWrapper> getDuplicates(Id recordId){
        System.debug('BS_ProjectsDuplicates - getDuplicates - recordId ' + recordId);

        List<ProjectWrapper> duplicatesProjects = new List<ProjectWrapper>();
        Set<Id> setIdProgetto = new Set<Id>();

        List<Id> idList = new List<Id>();
        idList.add(recordId);

        List<Datacloud.FindDuplicatesResult> results = Datacloud.FindDuplicatesByIds.findDuplicatesByIds(idList);

        if (results.size()> 0) {
            for (Datacloud.FindDuplicatesResult findDupeResult : results) {
                for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) {
                    for (Datacloud.MatchResult matchResult : dupeResult.getMatchResults()) {
                        for (Datacloud.MatchRecord matchRecord : matchResult.getMatchRecords()) {
                            System.debug('Duplicate Record: ' + matchRecord.getRecord());
                            Z_Progetto__c dupProj = (Z_Progetto__c) matchRecord.getRecord();
                            setIdProgetto.add(dupProj.Id);
                        }
                    }
                }
            }

            //mercato tipo indirizzo name titolare


            for(Z_Progetto__c prog : [SELECT Id, Name, Z_Mercato__c, Owner.Name, Z_Tipo_Lavoro__c, Z_Indirizzo__c, Z_CAP__c, Z_citta__c, Z_Provincia__c, Z_Nazione__c FROM Z_Progetto__c WHERE Id in:setIdProgetto]){
                ProjectWrapper prWr = new ProjectWrapper(prog);
                duplicatesProjects.add(prWr);
            }
        }

        return duplicatesProjects;
    }

    public class ProjectWrapper {
        @AuraEnabled public String indirizzoWr {get;set;}
        @AuraEnabled public String idWr {get;set;}
        @AuraEnabled public String ownerWr {get;set;}
        @AuraEnabled public String tipoLavoroWr {get;set;}
        @AuraEnabled public String nameWr {get;set;}
        @AuraEnabled public String mercatoWr {get;set;}

        public ProjectWrapper(Z_Progetto__c progetto) {

            idWr = progetto.Id;
            nameWr = progetto.Name;
            ownerWr = progetto.Owner.Name;
            tipoLavoroWr = progetto.Z_Tipo_Lavoro__c;
            progetto.Z_Indirizzo__c = progetto.Z_Indirizzo__c!=null?progetto.Z_Indirizzo__c+', ':'';
            progetto.Z_CAP__c = progetto.Z_CAP__c!=null?progetto.Z_CAP__c+', ':'';
            progetto.Z_citta__c = progetto.Z_citta__c!=null?progetto.Z_citta__c+', ':'';
            progetto.Z_Provincia__c = progetto.Z_Provincia__c!=null?progetto.Z_Provincia__c+', ':'';
            progetto.Z_Nazione__c = progetto.Z_Nazione__c!=null?progetto.Z_Nazione__c:'';
            if(String.isBlank(progetto.Z_Nazione__c) && String.isBlank(progetto.Z_Provincia__c) && String.isBlank(progetto.Z_citta__c) && String.isBlank(progetto.Z_CAP__c) && String.isBlank(progetto.Z_Indirizzo__c) ){
                indirizzoWr = '';
            } else {
                indirizzoWr =  progetto.Z_Indirizzo__c+progetto.Z_CAP__c+progetto.Z_citta__c+progetto.Z_Provincia__c+progetto.Z_Nazione__c;
            }

            mercatoWr = progetto.Z_Mercato__c;

        }
    }

}