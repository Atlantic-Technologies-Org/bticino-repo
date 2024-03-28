public class QueueClass implements Queueable {

	Set<Id> optyIdSet;
	Set<Id> oliIdSet;


	public QueueClass(Set<Id> optyIdSet, Set<Id> oliIdSet) {
		this.oliIdSet = oliIdSet;
		this.optyIdSet = optyIdSet;

	}

	public void execute(QueueableContext context) {
		system.debug('Debug4ScontoFinale QueueClass oliIdSet ' + oliIdSet + ' optyIdSet ' + optyIdSet);
		Database.executeBatch(new BatchUpdateScontoCommerciale(optyIdSet,oliIdSet), 200);
        //UtilOli.UpdateScontoCommerciale(optyIdSet,oliIdSet,righeList,true);
	}
}