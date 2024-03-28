@RestResource(urlMapping='/ContentVersion/v1/*')
global without sharing class RestContentVersions {

    @HttpGet
    global static string doGet() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        String contVersId = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
        List<contentDistribution> Distr = [Select id, DistributionPublicUrl, expiryDate 
                                           from ContentDistribution 
                                           where ContentVersionId =: contVersId and isDeleted = false and expiryDate > today
                                           order by CreatedDate desc];
        if(!Distr.isEmpty()){
            system.debug('§§§ Distr[0].DistributionPublicUrl: '+Distr[0].DistributionPublicUrl);
        	return Distr[0].DistributionPublicUrl;
        }
        else{
            string sReturn = '';
            DateTime dToday = datetime.now();
            DateTime dTomorrow = dToday.addDays(1);
            contentDistribution newDistr = new contentDistribution();
            newDistr.name = contVersId + ' - ' + string.valueOf(dToday);
            newDistr.ContentVersionId = contVersId;
            newDistr.PreferencesPasswordRequired = false;
            newDistr.ExpiryDate = dTomorrow;
            newDistr.PreferencesNotifyOnVisit = false;
            newDistr.PreferencesNotifyRndtnComplete = false;
            newDistr.PreferencesExpires = true;
            try{
                system.debug('creating new content distribution');
                insert newDistr;
            }
            catch(exception exep){
                system.debug('Error creating new content distribution');
                sReturn = 'There was a problem with the creation of the public link. Please contact your system administrator';
                return sReturn;
            }
            sReturn = newDistr.DistributionPublicUrl;
            system.debug('Content distribution created correctly. Link: '+sReturn + ' Id: '+newDistr.Id);
            List<contentDistribution> newDistribution = [Select id, DistributionPublicUrl, expiryDate 
                                           from ContentDistribution 
                                           where Id =: newDistr.Id];
            if(!newDistribution.isEmpty()){
                system.debug('re queried: '+newDistribution[0].DistributionPublicUrl);
                sReturn = newDistribution[0].DistributionPublicUrl;
            }
            else
                sReturn = 'There was a problem with the creation of the public link. Please contact your system administrator.';
            return sReturn;
        }
            
    }
}