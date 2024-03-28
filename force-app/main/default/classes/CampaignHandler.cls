/* 
*  Author:          Ettore Scudo 
*  Data creazione:  26/03/18
*  Descrizione:     Trigger handler for Campaign Trigger, containing all methods. Replaces and enhances old trigger 'Campaign_AI_Inserimento_Stati_Membri'
*/
public class CampaignHandler {

    private Boolean m_isExecuting = false;
    private Integer m_size=0;
    
    public CampaignHandler(boolean isExecuting,Integer size){
        m_isExecuting = isExecuting;
        m_size=size;
    }
    public void onAfterInsert(list<Campaign> triggerNew, Map<Id, Campaign> triggerNewMap){
        setCampaignMemberStatus(triggerNewMap, null);
    }
    public void onBeforeInsert(list<Campaign> triggerNew, Map<Id, Campaign> triggerNewMap){
        checkAreaProvinces(triggerNew, null);
        setCriteriCampaign(triggerNew, null);//BICSWITCHON POC4 Promo
    }
    public void onBeforeUpdate(list<Campaign> triggerNew, Map<Id, Campaign> triggerOldMap){
        checkAreaProvinces(triggerNew, triggerOldMap);
        setCriteriCampaign(triggerNew, triggerOldMap);//BICSWITCHON POC4 Promo
    }
/*    
    public void onAfterUpdate(list<Campaign> triggerNew, Map<Id, Campaign> triggerOldMap){
        setCampaignMemberStatus(triggerNew, triggerOldMap);
    }
*/    
    public static void checkAreaProvinces(List<Campaign> triggerNew, Map<Id, Campaign> triggerOldMap){
        
        Boolean isNew = false;
        if(triggerOldMap == null)
            isNew = true;
        List<ProvinceArea__mdt> provincesByAreaList = [Select Id, DeveloperName, MasterLabel, Area__c From ProvinceArea__mdt];
        if(provincesByAreaList.isEmpty())
            return;
        Map<String, List<ProvinceArea__mdt>> provincesByAreaMap= new Map<String, List<ProvinceArea__mdt>>();
        for(ProvinceArea__mdt prov: provincesByAreaList){
            if(provincesByAreaMap.containsKey(prov.Area__c)) {
                provincesByAreaMap.get(prov.Area__c).add(prov);
            } else {
                provincesByAreaMap.put(prov.Area__c, new ProvinceArea__mdt[]{prov});
            }
        }
        for(Campaign camp: triggerNew){
            if(isNew || camp.Z_TargetArea__c != triggerOldMap.get(camp.Id).Z_TargetArea__c || 
                camp.Z_TargetProvincia__c != triggerOldMap.get(camp.Id).Z_TargetProvincia__c){
                for(String area: provincesByAreaMap.keySet()){
                    String error = provinceCheckError(camp, area, provincesByAreaMap.get(area));
                    if(String.isNotBlank(error)){
                        camp.addError(error);
                        break;
                    }
                }
            }
        }
    }
    public static String provinceCheckError(Campaign campaign, String area, List<ProvinceArea__mdt> provinces){

        if(String.isNotBlank(campaign.Z_TargetArea__c) && !campaign.Z_TargetArea__c.contains(area)){
            //devo controllare che Z_TargetProvincia__c non contenga province dell'area
            if(String.isBlank(campaign.Z_TargetProvincia__c))
                return '';
            for(ProvinceArea__mdt prov: provinces){
                if(campaign.Z_TargetProvincia__c.contains(prov.DeveloperName))
                    return 'Hai selezionato una provincia dell\'area '+area+' senza selezionare l\'area stessa';
            }
            return '';
        }
        else{
            //devo controllare che sia selezionata almeno una provincia (se la provincia è vuota va bene però)
            if(String.isBlank(campaign.Z_TargetProvincia__c))
                return '';
            for(ProvinceArea__mdt prov: provinces){
                if(campaign.Z_TargetProvincia__c.contains(prov.DeveloperName))
                    return '';
            }
            return 'Hai selezionato l\'area '+area+' senza selezionare nessuna provincia dell\'area stessa';
        }
    }

    public static void setCampaignMemberStatus(Map< Id,Campaign> triggerNewMap, Map<Id, Campaign> triggerOldMap){
        
		Set<String> campaignTypesSet = new Set<String>(); 
        Set<String> updatedCampaignIds = new Set<String>();
        Set<String> campaignStatusSet = new Set<String>();  
        for(Campaign camp: triggerNewMap.values()){
            campaignTypesSet.add(camp.type);
        }
        // creating and populating map with campaign type as key and list of possible status as values
        Map<String, List<Stato_Membro_campagna_per_Tipo__mdt>> campaignStatusByType = getCampaignStatusByType(campaignTypesSet);
    
        List<CampaignMemberStatus> newCampStatusList = new List<CampaignMemberStatus>();
        
        // start of logic (bulkified)
        for(Campaign camp: triggerNewMap.values()){
            system.debug('°°°camp.Type: '+camp.Type);
            boolean isInsert = triggerOldMap == null ? true: false;
            Campaign oldCampaign = isInsert? null: triggerOldMap.get(camp.Id);
            //check in type is populated, and if is a key in the previosly created map
            if( !String.isEmpty(camp.type) && (isInsert || camp.type != oldCampaign.type )){  
                system.debug('°°°campaignStatusByType: '+campaignStatusByType);
                List<Stato_Membro_campagna_per_Tipo__mdt> allCampaignStatusList = new List<Stato_Membro_campagna_per_Tipo__mdt>();
                if(!campaignStatusByType.keyset().contains(camp.type))
                    continue;
                else
                	allCampaignStatusList = campaignStatusByType.get(camp.type);
                //creating the new status for the campaign(s)
                integer i = 0;
                For(Stato_Membro_campagna_per_Tipo__mdt singleStatus: allCampaignStatusList){
                    CampaignMemberStatus cms = New CampaignMemberStatus();    
                    // adding 20 to avoid conflict with default statuses
                    cms.SortOrder = singleStatus.Sort_Order__c == null? 20 + i: 20 + Integer.valueOf(singleStatus.Sort_Order__c);
                    i++;
                    cms.Label = singleStatus.Stato_Membro_Campagna__c;
                    cms.IsDefault = singleStatus.Default__c;
                    cms.HasResponded = singleStatus.Responded__c;
                    cms.CampaignId = camp.Id;
                    newCampStatusList.add(cms);
                    campaignStatusSet.add(singleStatus.Stato_Membro_Campagna__c);
                    updatedCampaignIds.add(camp.Id);
                }
            }
        }
        if(!newCampStatusList.isEmpty()){
            Savepoint sp = Database.setSavepoint();
            try{
                insert newCampStatusList;
                // check if there were default status to delete (only the new ones are used)
                List<CampaignMemberStatus> lCMS = [Select Id, Label, CampaignId, IsDefault, HasResponded 
													From CampaignMemberStatus 
												   Where CampaignId In:updatedCampaignIds
                                                   and Label Not In: campaignStatusSet];
                
                system.debug('§§§lCMS: '+lCMS);
                if(!lCMS.IsEmpty()) {
                    for(CampaignMemberStatus cms : lCMS) {
                        cms.IsDefault = false;
                    }
                    system.debug('§§§lCMS2: '+lCMS);
             		delete lCMS;
                }
                
            }catch(exception exc){
                system.debug('Apex error while inserting campaign Member Status for these campaigns: '+ triggerNewMap);
                Database.rollback(sp);

            }
        }
    }

    public static Map<String, List<Stato_Membro_campagna_per_Tipo__mdt>> getCampaignStatusByType(Set<String> campaignTypes){
        Map<String, List<Stato_Membro_campagna_per_Tipo__mdt>> campaignStatusByType = new Map<String, List<Stato_Membro_campagna_per_Tipo__mdt>>();
        List<Stato_Membro_campagna_per_Tipo__mdt> MdCampaignStatusList = [Select Id, TipoCampagna__r.MasterLabel,Stato_Membro_Campagna__c, 
                                                                          Default__c, Responded__c, Sort_Order__c
                                               from Stato_Membro_campagna_per_Tipo__mdt Where TipoCampagna__r.MasterLabel In: campaignTypes];
        
        for(Stato_Membro_campagna_per_Tipo__mdt statusList: MdCampaignStatusList){
            if(!campaignStatusByType.keyset().contains(statusList.TipoCampagna__r.MasterLabel))
                campaignStatusByType.put(statusList.TipoCampagna__r.MasterLabel, new List<Stato_Membro_campagna_per_Tipo__mdt>{statusList});
            else
                campaignStatusByType.get(statusList.TipoCampagna__r.MasterLabel).add(statusList);
        }
        system.debug('°°°campaignStatusByType: '+campaignStatusByType);
        return campaignStatusByType;
    }

    //BICSWITCHON POC4 Promo
    public static void setCriteriCampaign (List<Campaign> triggerNew, Map<Id, Campaign> triggerOldMap){
        for(Campaign camp : triggerNew){
            if(triggerOldMap == null){
                camp.MacroCatAbilitate__c = camp.Z_TargetMacrocategoria__c;
                camp.ProvinceAbilitate__c = camp.Z_TargetProvincia__c;
                camp.AreeAbilitate__c = camp.Z_TargetArea__c;
            }else{
                Campaign oldCamp = triggerOldMap.get(camp.Id);
                if(oldCamp!=null){
                    if(camp.Z_TargetMacrocategoria__c != oldCamp.Z_TargetMacrocategoria__c){
                        camp.MacroCatAbilitate__c = camp.Z_TargetMacrocategoria__c;
                    }
                    if(camp.Z_TargetProvincia__c != oldCamp.Z_TargetProvincia__c){
                        camp.ProvinceAbilitate__c = camp.Z_TargetProvincia__c;
                    }
                    if(camp.Z_TargetArea__c != oldCamp.Z_TargetArea__c){
                        camp.AreeAbilitate__c = camp.Z_TargetArea__c;
                    }
                }
            }
        }
    }
}