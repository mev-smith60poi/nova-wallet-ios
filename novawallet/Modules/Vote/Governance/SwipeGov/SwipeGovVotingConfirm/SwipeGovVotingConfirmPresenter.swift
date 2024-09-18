import Foundation
import SoraFoundation

final class SwipeGovVotingConfirmPresenter: BaseReferendumVoteConfirmPresenter {
    weak var view: SwipeGovVotingConfirmViewProtocol? {
        get { baseView as? SwipeGovVotingConfirmViewProtocol }
        set { baseView = newValue }
    }
    
    private let interactor: SwipeGovVotingConfirmInteractorInputProtocol
    private let wireframe: SwipeGovVotingConfirmWireframeProtocol
    
    private var votingItems: [VotingBasketItemLocal] = []

    init(
        initData: ReferendumVotingInitData,
        chain: ChainModel,
        selectedAccount: MetaChainAccountResponse,
        dataValidatingFactory: GovernanceValidatorFactoryProtocol,
        balanceViewModelFactory: BalanceViewModelFactoryProtocol,
        referendumFormatter: LocalizableResource<NumberFormatter>,
        referendumStringsViewModelFactory: ReferendumDisplayStringFactoryProtocol,
        lockChangeViewModelFactory: ReferendumLockChangeViewModelFactoryProtocol,
        baseInteractor: ReferendumVoteConfirmInteractorInputProtocol,
        interactor: SwipeGovVotingConfirmInteractorInputProtocol,
        wireframe: SwipeGovVotingConfirmWireframeProtocol,
        localizationManager: LocalizationManagerProtocol,
        logger: LoggerProtocol
    ) {
        self.interactor = interactor
        self.votingItems = initData.votingItems ?? []
        
        super.init(
            initData: initData,
            chain: chain,
            selectedAccount: selectedAccount,
            dataValidatingFactory: dataValidatingFactory,
            balanceViewModelFactory: balanceViewModelFactory,
            referendumFormatter: referendumFormatter,
            referendumStringsViewModelFactory: referendumStringsViewModelFactory,
            lockChangeViewModelFactory: lockChangeViewModelFactory,
            interactor: baseInteractor,
            wireframe: wireframe,
            localizationManager: localizationManager,
            logger: logger
        )
    }
    
    override func provideAmountViewModel() {
        guard
            let precision = chain.utilityAsset()?.displayInfo.assetPrecision,
            let amount = votingItems.max(by: { $0.amount < $1.amount })?.amount,
            let decimalAmount = Decimal.fromSubstrateAmount(
                amount,
                precision: precision
            ) else {
            return
        }

        let viewModel = balanceViewModelFactory.balanceFromPrice(
            decimalAmount,
            priceData: priceData
        ).value(for: selectedLocale)

        baseView?.didReceiveAmount(viewModel: viewModel)
    }
    
    override func refreshLockDiff() {
        guard let trackVoting = votesResult?.value else {
            return
        }

        interactor.refreshLockDiff(
            for: trackVoting,
            newVotes: votingItems.mapToVotes(),
            blockHash: votesResult?.blockHash
        )
    }
    
    override func refreshFee() {
        interactor.estimateFee(for: votingItems.mapToVotes())
    }
    
    override func confirm() {
        guard let assetInfo = chain.utilityAssetDisplayInfo() else {
            return
        }

        let params = GovernanceVoteValidatingParams(
            assetBalance: assetBalance,
            referendum: referendum,
            newVote: vote,
            selectedConviction: vote.voteAction.conviction(),
            fee: fee,
            votes: votesResult?.value?.votes,
            assetInfo: assetInfo
        )

        let handlers = GovernanceVoteValidatingHandlers(
            feeErrorClosure: { [weak self] in
                self?.refreshFee()
            }
        )

        DataValidationRunner.validateVote(
            factory: dataValidatingFactory,
            params: params,
            selectedLocale: selectedLocale,
            handlers: handlers,
            successClosure: { [weak self] in
                guard let self else {
                    return
                }

                view?.didStartLoading()
                interactor.submit(votingItems: votingItems)
            }
        )
    }
    
    override func setup() {
        super.setup()
        
        interactor.setup()
    }
}

extension SwipeGovVotingConfirmPresenter: SwipeGovVotingConfirmPresenterProtocol {}
