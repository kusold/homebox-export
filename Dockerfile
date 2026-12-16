FROM alpine:3.25@sha256:5cae533270ab7301a6d13ec3c452b0c9e5b5072dd042cd66a03b3d870b7ee0f1
ARG TARGETPLATFORM
# Add basic security through non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Install necessary runtime dependencies
RUN apk add --no-cache \
	ca-certificates \
	tzdata \
	&& update-ca-certificates

# Create necessary directories with proper permissions
RUN mkdir /app /export \
	&& chown -R appuser:appgroup /app /export

# Copy binary from goreleaser
COPY --chown=appuser:appgroup ${TARGETPLATFORM}/homebox-export /app/homebox-export

# Switch to non-root user
USER appuser:appgroup

# Set working directory
WORKDIR /app

# Default export directory
VOLUME ["/export"]

# Environment variables with defaults
ENV HOMEBOX_SERVER="" \
	HOMEBOX_USER="" \
	HOMEBOX_PASS="" \
	HOMEBOX_OUTPUT="/export" \
	HOMEBOX_PAGESIZE="100"

# Set entrypoint and default command
ENTRYPOINT ["/app/homebox-export"]
CMD ["export"]
