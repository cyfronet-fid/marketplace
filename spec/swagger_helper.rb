# frozen_string_literal: true

require "rails_helper"

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  # NOTE: If you're using the rswag-api to serve API descriptions, you'll need
  # to ensure that it's configured to serve Swagger from the same folder
  config.openapi_root = Rails.root.join("swagger")

  # Define one or more Swagger documents and provide global metadata for each one
  # When you run the 'rswag:specs:swaggerize' rake task, the complete Swagger will
  # be generated at the provided relative path under swagger_root
  # By default, the operations defined in spec files are added to the first
  # document below. You can override this behavior by adding a swagger_doc tag to the
  # the root example_group in your specs, e.g. describe '...', swagger_doc: 'v2/swagger.json'
  config.openapi_specs = {
    "v1/offering_swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "EOSC Marketplace Offering API",
        version: "v1",
        # TODO: Change description
        description: "Documentation of the EOSC Marketplace REST API for integration of other software systems"
      },
      paths: {},
      components: {
        securitySchemes: {
          authentication_token: {
            type: :apiKey,
            name: "X-User-Token",
            in: :header
          }
        }
      }
    },
    "v1/ordering_swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "EOSC Marketplace Ordering API",
        version: "v1",
        description: "API for Order Management Systems to integrate with EOSC Marketplace ordering process"
      },
      paths: {},
      components: {
        securitySchemes: {
          authentication_token: {
            type: :apiKey,
            name: "X-User-Token",
            in: :header
          }
        }
      }
    },
    "v1/ess_swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "EOSC Marketplace search API",
        version: "v1",
        description: "API for Search Service to integrate with EOSC Marketplace collections"
      },
      paths: {},
      components: {
        securitySchemes: {
          authentication_token: {
            type: :apiKey,
            name: "X-User-Token",
            in: :header
          }
        }
      }
    },
    "v1/statistics_swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "EOSC Marketplace Statistics API",
        version: "v1",
        description:
          "Service statistics of this Node for the Resource Catalogue, by PID. Any user token reads them; " \
          "no role is needed. Without start_date and end_date, the figures are all-time and match the ones ESS " \
          "sends; with them, they count what happened from start_date through end_date. With interval, each " \
          "Service also gets a series of the figures by period."
      },
      paths: {},
      components: {
        securitySchemes: {
          authentication_token: {
            type: :apiKey,
            name: "X-User-Token",
            in: :header
          }
        }
      }
    },
    "v1/users_swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "EOSC User API",
        version: "v1",
        description: "API for external clients loading user configuration"
      },
      paths: {},
      components: {
        securitySchemes: {
          authentication_token: {
            type: :apiKey,
            name: "X-User-Token",
            in: :header
          }
        }
      }
    },
    "v1/catalogue_swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "Catalogue API",
        version: "v1",
        description: "Public Catalogue endpoints for EOSC Marketplace"
      },
      paths: {},
      components: {
        schemas: {
          CatalogueService: {
            type: :object,
            description: "Subset of the Service entity as published in Catalogue API",
            properties: {
              id: {
                type: :string,
                description: "PID"
              },
              webpage: {
                type: :string,
                nullable: true
              },
              tags: {
                type: :array,
                items: {
                  type: :string
                }
              },
              languageAvailabilities: {
                type: :array,
                items: {
                  type: :string
                }
              },
              trl: {
                type: :string,
                nullable: true,
                example: "trl-9"
              },
              userManual: {
                type: :string,
                nullable: true
              },
              termsOfUse: {
                type: :string,
                nullable: true
              },
              privacyPolicy: {
                type: :string,
                nullable: true
              },
              accessPolicy: {
                type: :string,
                nullable: true
              },
              orderType: {
                type: :string,
                example: "order_type-open_access"
              },
              logo: {
                type: :string,
                format: :uri
              },
              alternativeIdentifiers: {
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    type: {
                      type: :string
                    },
                    value: {
                      type: :string
                    }
                  },
                  required: %w[type value]
                }
              },
              abbreviation: {
                type: :string,
                nullable: true
              },
              name: {
                type: :string
              },
              description: {
                type: :string,
                nullable: true
              },
              tagline: {
                type: :string,
                nullable: true
              },
              targetUsers: {
                type: :array,
                items: {
                  type: :string
                }
              },
              accessModes: {
                type: :array,
                items: {
                  type: :string
                }
              },
              helpdeskEmail: {
                type: :string,
                nullable: true
              },
              securityContactEmail: {
                type: :string,
                nullable: true
              },
              scientificDomains: {
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    scientificDomain: {
                      type: :string,
                      example: "scientific_domain-natural_sciences"
                    },
                    scientificSubdomain: {
                      type: :string,
                      example: "scientific_subdomain-natural_sciences-biological_sciences"
                    }
                  },
                  required: ["scientificDomain"]
                }
              },
              categories: {
                type: :array,
                items: {
                  type: :object,
                  properties: {
                    category: {
                      type: :string,
                      example: "category-access_physical_and_einfrastructures-compute"
                    },
                    subcategory: {
                      type: :string,
                      example: "subcategory-access_physical_and_einfrastructures-compute-orchestration"
                    }
                  },
                  required: ["category"]
                }
              }
            },
            required: %w[id name logo orderType]
          }
        }
      }
    },
    "v1/search_swagger.json" => {
      openapi: "3.0.1",
      info: {
        title: "EOSC Marketplace Search API",
        version: "v1",
        description: "API for searching and filtering services with advanced Elasticsearch capabilities"
      },
      paths: {},
      components: {
        securitySchemes: {
          authentication_token: {
            type: :apiKey,
            name: "X-User-Token",
            in: :header
          }
        },
        schemas: {
          SearchResponse: {
            type: :object,
            properties: {
              results: {
                type: :array,
                items: {
                  type: :object
                }
              },
              offers: {
                type: :object,
                additionalProperties: {
                  type: :array,
                  items: {
                    type: :object
                  }
                }
              },
              pagination: {
                type: :object,
                properties: {
                  current_page: {
                    type: :integer
                  },
                  total_pages: {
                    type: :integer
                  },
                  total_count: {
                    type: :integer
                  },
                  per_page: {
                    type: :integer
                  }
                }
              },
              highlights: {
                type: :object,
                additionalProperties: {
                  type: :array,
                  items: {
                    type: :string
                  }
                }
              },
              facets: {
                type: :object,
                properties: {
                  categories: {
                    type: :array,
                    items: {
                      type: :object
                    }
                  },
                  scientific_domains: {
                    type: :array,
                    items: {
                      type: :object
                    }
                  },
                  providers: {
                    type: :array,
                    items: {
                      type: :object
                    }
                  },
                  research_activities: {
                    type: :array,
                    items: {
                      type: :object
                    }
                  },
                  rating: {
                    type: :array,
                    items: {
                      type: :object
                    }
                  },
                  order_type: {
                    type: :array,
                    items: {
                      type: :object
                    }
                  }
                }
              }
            }
          },
          ErrorResponse: {
            type: :object,
            properties: {
              error: {
                type: :string
              }
            }
          },
          ValidationErrorResponse: {
            type: :object,
            properties: {
              errors: {
                type: :array,
                items: {
                  type: :string
                }
              }
            }
          }
        }
      }
    }
  }

  # Specify the format of the output Swagger file when running 'rswag:specs:swaggerize'.\
  # The swagger_docs configuration option has the filename including format in
  # the key, this may want to be changed to avoid putting yaml in json files.
  # Defaults to json. Accepts ':json' and ':yaml'.
  config.openapi_format = :json

  # rswag resolves the file $refs of a schema against the working directory:
  # https://github.com/rswag/rswag/issues/393
  config.around(:each, :swagger_doc) { |example| Dir.chdir(Rails.root.join("swagger/v1")) { example.run } }
end
