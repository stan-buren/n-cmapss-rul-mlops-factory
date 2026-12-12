"""
DRAFT: Factory State Machine (Lifecycle Controller)

[STATUS]: REFACTORING REQUIRED
[GOAL]: To be moved to core.orchestration and made infrastructure-agnostic.
[NOTE]: Current implementation is a process-level singleton.
"""

import structlog

logger = structlog.get_logger(__name__)

class FactoryStateControllerError(Exception):
    """Raised when an illegal state transition is attempted in the Controller."""
    pass

class FactoryStateController:
    """
    STRICT STATE MACHINE: Enforces the lifecycle of the RUL Factory.
    Prevents illegal transitions (e.g., training before data ingestion).
    """

    # The single source of truth for allowed transitions
    # [FIXME]: Remove infrastructure-specific names like GCS.
    _TRANSITIONS = {
        "PENDING": {"INGEST_COMPLETE"},
        "INGEST_COMPLETE": {"FETCH_COMPLETE", "TRAIN_COMPLETE", "ABORT"},
        "FETCH_COMPLETE": {"TRAIN_COMPLETE", "FETCH_COMPLETE"},
        "TRAIN_COMPLETE": {"SAVE_TO_GCS", "ABORT"},
        "SAVE_TO_GCS": {"PROMOTE_TO_PROD", "ABORT"},
        "PROMOTE_TO_PROD": {"PENDING", "ABORT"},
        "ABORT": set()
    }

    _CURRENT_STATE = "PENDING"

    @classmethod
    def transition(cls, event: str) -> None:
        """Attempt to move the factory to a new state."""
        if event not in cls._TRANSITIONS[cls._CURRENT_STATE]:
            raise FactoryStateControllerError(
                f"ILLEGAL TRANSITION: Cannot move from '{cls._CURRENT_STATE}' "
                f"to '{event}'"
            )
        cls._CURRENT_STATE = event
        logger.info("factory_state_transition", new_state=event)

    @classmethod
    def get_state(cls) -> str:
        """Return the current immutable state."""
        return cls._CURRENT_STATE
